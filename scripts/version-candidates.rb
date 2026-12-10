#!/usr/bin/env ruby
#
# Created by Nicolas Bush on 09/12/2026.
#

# Candidats de la vérification d'une version : les endroits où un ticket B a pu défaire le
# travail d'un ticket A, une fois les tickets fusionnés dans la release.
# - Type 1, `resolutions` : fusions de la plage résolues à la main (`--remerge-diff` non vide).
# - Type 2, `pairs` : lignes ajoutées par la fusion d'un ticket A, absentes de la pointe, et le
#   ticket B qui les a retirées (`git log -S`).
# Le script ne juge rien : il liste les candidats que le skill `version-check` donne aux agents.
#
# Plages :
# - A : toute la version, du commit `chore(release): X.Y.Z` à la pointe, fusions de releases
#   inférieures comprises.
# - B : du dernier tag staging de la version à la pointe. Toute la version avec `--all`, ou
#   quand la version n'a pas encore de tag staging.
#
# Usage : ruby .claude/scripts/version-candidates.rb <remote>/release/X.Y.Z [--all]
# Sortie JSON sur stdout. Arrêt : code 1 et une ligne sur stderr.
# Config lue dans `.claude/workflow.yml` : `tracker.key_prefix`, `releases.build_tag`.

require "json"
require "open3"
require "set"
require "yaml"

# Fichiers de dépendances, de tests, de localisation ou de documentation, où une ligne retirée
# ne défait aucune logique.
IGNORED_FILE = %r{
  (\A|/)Package\.swift\z | (\A|/)Package\.resolved\z |
  \.xctestplan\z | \.strings\z | \.stringsdict\z | \.xcstrings\z | \.md\z
}x
# Lignes sans contenu propre : ponctuation seule, mot-clé seul, commentaire vide.
TRIVIAL_LINE = %r!
  \A[\s{}()\[\],;:]*\z |
  \A(\}\s*)?(else|default|break|return|continue|fallthrough|@MainActor|@objc|private|public|final|static)\s*[{:]?\z |
  \A//[/\s]*\z | \A//\s*MARK:
!x
TRIVIAL_LENGTH = 4
# Fichier généré : son en-tête le dit dans ses 5 premières lignes. Le script reconnaît ainsi le
# fichier généré de chaque projet, sans le nommer.
GENERATED_HEADER = /Generated|DO NOT EDIT/

def git(*arguments)
  output, error, status = Open3.capture3("git", *arguments)
  abort("git #{arguments.first(3).join(' ')} a échoué : #{error.lines.first&.strip}") unless status.success?
  output
end

# Lecture qui tolère l'absence : fichier supprimé à la pointe, commit sans parent.
def git_optional(*arguments)
  output, _error, status = Open3.capture3("git", *arguments)
  status.success? ? output : nil
end

def ancestor?(commit, descendant)
  system("git", "merge-base", "--is-ancestor", commit, descendant)
end

def ignored_path?(path)
  IGNORED_DIRECTORIES.any? { |directory| path.start_with?(directory) } || IGNORED_FILE.match?(path)
end

def generated?(content)
  GENERATED_HEADER.match?(content.each_line.first(5).join.scrub)
end

def trivial_line?(line)
  line.length < TRIVIAL_LENGTH || TRIVIAL_LINE.match?(line)
end

# Regex d'un tag de build, depuis le gabarit `releases.build_tag` (`{version}+{build}.{environment}`).
def build_tag_pattern(template, version:, environment:)
  pattern = Regexp.escape(template)
    .sub(Regexp.escape("{version}"), version)
    .sub(Regexp.escape("{build}"), "(?<build>\\d+)")
    .sub(Regexp.escape("{environment}"), environment)
  Regexp.new("\\A#{pattern}\\z")
end

root = git("rev-parse", "--show-toplevel").strip
Dir.chdir(root)
CONFIG = YAML.load_file(".claude/workflow.yml")
KEY = Regexp.new("#{Regexp.escape(CONFIG.dig('tracker', 'key_prefix') || abort('Clé tracker.key_prefix absente de .claude/workflow.yml'))}\\d+")
BUILD_TAG = CONFIG.dig("releases", "build_tag") || abort("Clé releases.build_tag absente de .claude/workflow.yml")
# Dossiers sans code de l'app : documents, outillage des sessions, fichiers de localisation
# (module `translations`), que l'export des traductions réécrit.
IGNORED_DIRECTORIES = ["docs/", ".claude/", CONFIG.dig("translations", "localizables")]
  .compact.map { |directory| directory.end_with?("/") ? directory : "#{directory}/" }.freeze

release = ARGV.find { |argument| !argument.start_with?("--") } || abort("Usage : version-candidates.rb <remote>/release/X.Y.Z [--all]")
all = ARGV.include?("--all")
version = release[%r{(?:\A|/)release/(\d+\.\d+\.\d+)\z}, 1] || abort("Ref sans release/X.Y.Z : #{release}")
head = git("rev-parse", "--verify", "#{release}^{commit}").strip

# Début de la version : le commit `chore(release): X.Y.Z` ancêtre de la pointe.
release_subject = "chore(release): #{version}"
version_start = git("log", "--format=%H %s", "--fixed-strings", "--grep=#{release_subject}", head)
  .lines.map { |line| line.chomp.split(" ", 2) }
  .find { |_sha, subject| subject == release_subject }&.first
abort("Commit « #{release_subject} » absent de #{release}") unless version_start

# Dernier tag staging de la version. Un tag qui n'est pas ancêtre de la pointe veut dire que la
# release a été réécrite après le build : la plage de B serait fausse.
staging_pattern = build_tag_pattern(BUILD_TAG, version: Regexp.escape(version), environment: "staging")
last_staging_tag = git("tag", "--list").lines.map(&:strip)
  .filter_map { |tag| (match = staging_pattern.match(tag)) && [match[:build].to_i, tag] }
  .max&.last
if last_staging_tag && !ancestor?(last_staging_tag, head)
  abort("Tag #{last_staging_tag} absent de l'historique de #{release} : release réécrite après le build")
end
range_from = all || last_staging_tag.nil? ? version_start : git("rev-parse", "#{last_staging_tag}^{commit}").strip

# Dernier tag prod de la plus haute version publiée inférieure : la release doit le contenir.
# Les versions plus anciennes sont contenues dans celle-ci, ou abandonnées.
prod_pattern = build_tag_pattern(BUILD_TAG, version: "(?<version>\\d+\\.\\d+\\.\\d+)", environment: "prod")
previous_prod_tag = git("tag", "--list").lines.map(&:strip)
  .filter_map { |tag| (match = prod_pattern.match(tag)) && [Gem::Version.new(match[:version]), match[:build].to_i, tag] }
  .select { |tag_version, _build, _tag| tag_version < Gem::Version.new(version) }
  .max&.last
missing_prod_tags = previous_prod_tag && !ancestor?(previous_prod_tag, head) ? [previous_prod_tag] : []

# Propriétaire de chaque commit de la version : le ticket dont la fusion dans une release l'a
# apporté, sinon un pseudo-ticket (`develop 1a2b3c4d5` pour une fusion de branche longue,
# `direct 1a2b3c4d5` pour un commit fait sur la release). Fusions parcourues de la plus ancienne
# à la plus récente : un commit appartient à la première fusion qui l'apporte.
MERGE_SUBJECT = /\AMerge branch '(?<source>[^']+)' into (?<target>\S+)/
owners = {}
ticket_merges = []
git("log", "--merges", "--topo-order", "--reverse", "--format=%H %P%x09%s", "#{version_start}..#{head}").each_line do |line|
  shas, subject = line.chomp.split("\t", 2)
  merge, first_parent, second_parent = shas.split(" ")
  match = MERGE_SUBJECT.match(subject)
  next unless match && match[:target].match?(%r{\A(release|poc)/})

  key = match[:source][KEY]
  owner = key || "#{match[:source]} #{merge[0, 9]}"
  ticket_merges << { merge: merge, key: key } if key
  owners[merge] ||= owner
  git("rev-list", "#{first_parent}..#{second_parent}").each_line { |sha| owners[sha.strip] ||= owner }
end
owner_of = ->(sha) { owners[sha] || "direct #{sha[0, 9]}" }
b_range = git("rev-list", "#{range_from}..#{head}").lines.map(&:strip).to_set

# Contenu de chaque fichier à la pointe, vide pour un fichier supprimé. Il sert à reconnaître un
# fichier généré, puis une ligne encore présente (type 2). Un fichier généré supprimé ou renommé
# à la pointe n'a plus d'en-tête : ses lignes deviennent des candidats, que l'agent juge voulus.
head_contents = Hash.new { |cache, path| cache[path] = git_optional("show", "#{head}:#{path}") || "" }
ignored = ->(path) { ignored_path?(path) || generated?(head_contents[path]) }

# Type 1 : fusions de la plage de B résolues à la main. Sans pathspec : avec un pathspec,
# `git log` élague les fusions identiques à un parent, même résolues à la main.
resolutions = []
current = nil
# Fusion d'un `git subtree` écartée : ses chemins sont relatifs au sous-dossier, et le paquet
# tiré n'est pas un ticket de la version.
git("log", "--merges", "--remerge-diff", "--format=@@merge %H %P%x09%s", "#{range_from}..#{head}").each_line do |line|
  if line.start_with?("@@merge ")
    shas, subject = line.delete_prefix("@@merge ").chomp.split("\t", 2)
    sha, _first_parent, second_parent = shas.split(" ")
    subtree = git("log", "-1", "--format=%B", second_parent).include?("git-subtree-dir:")
    current = subtree ? nil : { "merge" => sha, "subject" => subject, "files" => [] }
    resolutions << current if current
  elsif current && (path = line[%r{\Adiff --git a/(.+) b/}, 1]) && !ignored.(path)
    current["files"] << path unless current["files"].include?(path)
  end
end
resolutions.reject! { |resolution| resolution["files"].empty? }

# Type 2 : lignes ajoutées par la fusion de chaque ticket A, absentes de la pointe. Une ligne
# encore présente dans le fichier, même au sein d'une autre ligne, n'est pas retirée : c'est
# aussi la règle de `git log -S`, qui cherche ensuite le commit qui l'a retirée.
pairs = Hash.new { |grouped, group_key| grouped[group_key] = { lines: [], moved: [], revert: false } }
ticket_merges.each do |ticket_merge|
  merge = ticket_merge[:merge]
  path = nil
  git("diff", "--unified=0", "--no-color", "--no-ext-diff", "#{merge}^1", merge).each_line do |line|
    if line.start_with?("+++ ")
      path = line.chomp.delete_prefix("+++ ").delete_prefix("b/")
      path = nil if path == "/dev/null" || ignored.(path)
      next
    end
    next unless path && line.start_with?("+") && !line.start_with?("+++")

    text = line[1..].strip
    next if trivial_line?(text) || head_contents[path].include?(text)

    # Commit qui a retiré la ligne : le plus récent qui change son nombre d'occurrences.
    # Sans commit simple, une résolution de conflit l'a retirée : le `-S` des fusions passe
    # par leur `--remerge-diff`.
    remover = git("log", "-S#{text}", "--format=%H", "#{merge}..#{head}", "--", path).lines.first&.strip
    remover ||= git("log", "--merges", "--diff-merges=remerge", "-S#{text}", "--format=@@merge %H", "#{merge}..#{head}", "--", path)
      .lines.find { |line| line.start_with?("@@merge ") }&.delete_prefix("@@merge ")&.strip
    # Fichier supprimé par une branche partie avant A : la ligne n'y a jamais été, aucun `-S`
    # ne la voit partir. B est le commit qui a supprimé le fichier.
    if remover.nil? && head_contents[path].empty?
      remover = git("log", "--diff-filter=D", "--format=%H", "-1", "#{merge}..#{head}", "--", path).strip
      remover = nil if remover.empty?
    end
    owner_b = remover ? owner_of.(remover) : "inconnu"
    next if owner_b == ticket_merge[:key]
    next if remover && !b_range.include?(remover)

    group = pairs[[ticket_merge[:key], owner_b, path]]
    next if group[:lines].include?(text)

    group[:lines] << text
    group[:moved] << !git_optional("grep", "--quiet", "--fixed-strings", "-e", text, head, "--", ".", ":!#{path}").nil?
    message = remover ? git("log", "-1", "--format=%B", remover) : ""
    reverted = message.scan(/This reverts commit (\h+)/).flatten
    group[:revert] ||= reverted.any? { |sha| (full = git_optional("rev-parse", sha)&.strip) && owner_of.(full) == ticket_merge[:key] }
  end
end

puts JSON.generate(
  "head" => head,
  "range" => { "start" => version_start, "from" => range_from, "to" => head },
  "missing_prod_tags" => missing_prod_tags,
  "resolutions" => resolutions,
  "pairs" => pairs.map do |(a, b, path), group|
    { "a" => a, "b" => b, "file" => path, "lines" => group[:lines], "moved" => group[:moved].all?, "revert" => group[:revert] }
  end
)
