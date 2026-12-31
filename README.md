# my-ticket-workflow

Skills Claude Code pour conduire un projet iOS par tickets et par versions : démarrage, pause,
reprise et clôture d'un ticket, chores d'outillage, planification et clôture des versions, revue
du diff. Les textes des skills sont en français.

Le paquet ne contient aucune valeur propre à un projet. Chaque projet l'intègre par
`git subtree --squash` à une version taguée, sous `.claude/vendor/my-ticket-workflow`, et le
rend visible à Claude Code par des liens relatifs. Il garde sa configuration
`.claude/workflow.yml` et son `.claude/settings.json`.

## Contenu

```text
workflow/FORMAT.md, RULES.md     règles communes aux skills
workflow/config-schema.yml       clés permises de .claude/workflow.yml, lu par check.sh
workflow/adapters/               geste propre à un service (Jira, GitHub, Bitbucket…)
skills/                          ticket-*, chore, version-*, show-diff
agents/                          agents de revue review-*, lancés par ticket-review
scripts/, hooks/                 status line, phase, onglet herdr, hook commit-msg, memories,
                                 link.sh (liens du projet), check.sh (contrôle de l'installation),
                                 setup-output-style.sh (lien du style de sortie)
output-styles/sections.md        style de sortie des réponses, lié depuis ~/.claude
rules/manual-tests.md            protocole des tests manuels
docs/SKILLS.md, WORKFLOW.md, COMMITS.md  usage des skills, cycle git, format des commits
VERSION, CHANGELOG.md            version du paquet, migration de chaque version
```

Le paquet n'a ni `CLAUDE.md` ni `AGENTS.md` : Claude Code les chargerait dès la lecture d'un de
ses fichiers. Les chemins cités par les skills sont ceux du projet (`.claude/workflow/FORMAT.md`),
atteints par les liens.

`docs/SKILLS.md` décrit chaque skill. `docs/WORKFLOW.md` § 7 décrit la mise en place d'un projet.

## Prérequis

- Claude Code, `git`, `bash`, `jq`, `yq` de mikefarah en v4, `rg` (ripgrep), `ruby` (relevé des traductions).
- Tracker : MCP Atlassian (Jira), ou MCP GitHub et `GITHUB_PERSONAL_ACCESS_TOKEN` (issues GitHub).
- Projet iOS : MobileBuildMCP (builds, simulateur dédié) et Xcode.
- Modules optionnels (`modules` de la config) : Maestro (`maestro`), Crashlytics par le MCP
  Firebase (`crash_reporter`), POEditor (`translations`).
- herdr, facultatif : nom de l'onglet de la session.

## Installation dans un projet

Depuis la racine du projet, dans une branche d'outillage, working tree propre. Un `.gitignore`
qui ignore `vendor/` (gems) ignore aussi le paquet : ajouter `!.claude/vendor/` après sa règle.

1. Ajouter le paquet à sa dernière version :

   ```sh
   git subtree add --prefix .claude/vendor/my-ticket-workflow \
     https://github.com/cordechasse/my-ticket-workflow.git v1.0.0 --squash
   ```

2. Déclarer les entrées de `.claude/settings.json` (§ « Réglages »).
3. Écrire `.claude/workflow.yml` (§ « Configuration »).
4. Installer le relais du hook `commit-msg` dans le dossier des hooks, commun aux worktrees. Le
   relais lance `.claude/scripts/commit-msg-hook.sh` du worktree courant : chaque branche suit sa
   version du paquet, sans recopie à chaque montée. L'installation du projet (`make setup`, par
   exemple) refait ce geste :

   ```sh
   hooks=$(git rev-parse --git-path hooks)
   cp .claude/vendor/my-ticket-workflow/scripts/commit-msg-relay.sh "$hooks/commit-msg"
   chmod +x "$hooks/commit-msg"
   ```

5. Créer les liens relatifs, puis contrôler l'installation (§ « Liens », § « Contrôle ») :

   ```sh
   .claude/vendor/my-ticket-workflow/scripts/link.sh
   ```

6. Lier le style de sortie (§ « Style de sortie »). L'installation du projet (`make setup`, par
   exemple) refait ce geste :

   ```sh
   .claude/scripts/setup-output-style.sh
   ```

7. Suivre `docs/WORKFLOW.md` § 7 (statuts du tracker, tags de build, memories citées), jusqu'à un
   `.claude/scripts/check.sh` muet.

### Liens

Chaque lien est relatif à son dossier, pour rester valide dans un autre clone ou un worktree.
`scripts/link.sh` les crée d'après le contenu du paquet : un skill ou une doc ajoutés par une
version reçoivent leur lien. Il signale un fichier réel à la place d'un lien sans y toucher, et
liste les liens morts, à retirer à la main. `link.sh --check` liste les écarts sans rien créer.

| Lien dans le projet           | Cible                                                |
|-------------------------------|------------------------------------------------------|
| `.claude/skills/<skill>` (12) | `../vendor/my-ticket-workflow/skills/<skill>`        |
| `.claude/workflow`            | `vendor/my-ticket-workflow/workflow`                 |
| `.claude/scripts`             | `vendor/my-ticket-workflow/scripts`                  |
| `.claude/hooks`               | `vendor/my-ticket-workflow/hooks`                    |
| `.claude/rules/paquet`        | `../vendor/my-ticket-workflow/rules`                 |
| `.claude/agents/paquet`       | `../vendor/my-ticket-workflow/agents`                |
| `docs/<doc>.md` (3)           | `../.claude/vendor/my-ticket-workflow/docs/<doc>.md` |

Les 14 skills : `chore`, `epic-resume`, `show-diff`, `ticket-check`, `ticket-close`, `ticket-pause`,
`ticket-resume`, `ticket-review`, `ticket-start`, `version-check`, `version-close`, `version-health`,
`version-hotfix`, `version-start`. Les 3 docs : `SKILLS.md`, `WORKFLOW.md`, `COMMITS.md`.

Les dossiers `.claude/scripts`, `.claude/hooks` et `.claude/workflow` appartiennent au paquet en
entier. Un script local va dans `scripts/` du projet. Une règle locale va dans `.claude/rules/`,
hors de `paquet/`. Un agent local va dans `.claude/agents/`, hors de `paquet/`. La spécialisation
d'un agent de revue va dans `.claude/review/<agent>.md`. Un skill local va dans `.claude/skills/`, à côté des liens.

### Style de sortie

`output-styles/sections.md` fixe le rendu des réponses dans le terminal : sections, hiérarchie
par listes, repères `Cn` et `Qn`, ligne d'état. Claude Code lit les styles dans
`~/.claude/output-styles/`, hors de tout projet. `scripts/setup-output-style.sh` y pose un lien
absolu vers le style du paquet, dans le checkout principal du projet :

```text
~/.claude/output-styles/sections.md ──▶ <checkout principal>/.claude/vendor/
                                          my-ticket-workflow/output-styles/sections.md
```

Un fichier réel à la place du lien est sauvegardé en `sections.md.backup.<date>`. Un lien vers
une autre cible est remplacé : le dernier projet installé fournit le style. Le lien suit la
branche du checkout principal : un style modifié dans une branche agit après sa fusion et un
nouveau lancement du script. Le style s'active dans les réglages de l'utilisateur
(`"outputStyle": "Sections"` de `~/.claude/settings.json`, ou `/config`). Claude Code lit le
style au démarrage d'une session : une retouche agit à la session suivante.

Le numéro du bloc ÉCHANGE vient d'un hook `UserPromptSubmit` de l'utilisateur, hors du paquet,
qui écrit « Index de cet échange : NNN ». Sans ce hook, le bloc affiche `···`.

### Réglages

Le projet garde son `.claude/settings.json`. Il déclare la status line et les hooks du paquet :

```json
{
  "statusLine": {
    "type": "command",
    "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/scripts/statusline.sh"
  },
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|clear",
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/ticket-detect.sh",
            "timeout": 10
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "mcp__MobileBuildMCP__build_(run_)?sim",
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/build-state.sh",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

Une version qui ajoute un hook le dit dans « Migration » de `CHANGELOG.md`.

### Configuration

Exemple, pour un tracker Jira et une forge GitHub :

```yaml
tracker:
  provider: jira
  site: example.atlassian.net
  project: APP
  key_prefix: "APP-"
  reader: Alex
  reader_profile: "le responsable produit, qui ne lit pas le code"
  types:
    bug: { name: Bug, build_state: fait }
    task: { name: Task, build_state: fait }
    story: { name: Story }                 # facultatif ; build_state absent : dans-un-build
  states:
    en-cours: { name: In Progress, transition: 21 }
    a-livrer: { name: Ready for release, transition: 51 }
    dans-un-build: { name: In build, transition: 41 }
    fait: { name: Done, transition: 31 }
forge:
  provider: github
releases:
  published: git-tags
  integration_branch: develop
  closed_release_also_into: main
  version_file: Config/Base.xcconfig
  version_line: "MARKETING_VERSION = "
  build_tag: "{version}+{build}.{environment}"
app:
  bundle_id: com.example.app
  staging_bundle_id: com.example.app.staging
simulator:
  device_type: com.apple.CoreSimulator.SimDeviceType.iPhone-16
modules:
  maestro: true
  simulator: true
  translations: none
  crash_reporter: none
  poc: false
```

Chaque clé est décrite dans `.claude/workflow/FORMAT.md` § « Configuration » et dans les
adaptateurs qu'elle désigne. Deux clés facultatives remplacent le dépôt du paquet, pour un fork
ou un essai sur un dépôt jetable : `package.url` pour la lecture, en HTTPS, et `package.push_url`
pour le push. Les deux désignent le même dépôt : sans `package.push_url`, le push prend
`package.url`. Sans elles, les constantes de `.claude/scripts/check.sh` s'appliquent.
`workflow/config-schema.yml` liste les clés permises, obligatoires
ou requises par un module, et les valeurs permises.

### Contrôle

`.claude/scripts/check.sh`, depuis un dossier du projet : code 0 sans rien afficher, ou code 1
et une ligne par écart. Il contrôle :
- la config contre le schéma (clé requise absente, clé inconnue, valeur hors liste) et
  l'adaptateur de chaque service désigné
- la status line et chaque hook du paquet déclarés dans `.claude/settings.json`
- les liens (`link.sh --check`), le lien global du style de sortie (absent ou mort), les
  memories citées par le paquet, le relais du hook `commit-msg` installé
- la copie du paquet : ni `CLAUDE.md` ni `AGENTS.md`, aucune édition commitée dans le projet et
  pas encore renvoyée, commit d'origine égal au tag de `VERSION` (dépôt du paquet lu par
  `git ls-remote`, contrôle sauté hors réseau avec une ligne d'information)
- les fichiers locaux du projet (`CLAUDE.md`, `docs/`, règles et skills locaux, `.claude/review/`) : chemins
  `.claude/…` et `docs/…` et skills `/<nom>` cités qui n'existent pas.

## Montée de version

Dans une branche d'outillage du projet, working tree propre :

1. Lire `CHANGELOG.md` du paquet, de la version installée
   (`.claude/vendor/my-ticket-workflow/VERSION`) à la version visée.
2. Tirer la version :

   ```sh
   git subtree pull --prefix .claude/vendor/my-ticket-workflow \
     https://github.com/cordechasse/my-ticket-workflow.git vX.Y.Z --squash
   ```

3. `.claude/scripts/link.sh` : liens des skills et des docs ajoutés, liens morts listés, à
   retirer à la main.
4. Suivre chaque « Migration » du CHANGELOG, dans l'ordre des versions, jusqu'à un
   `.claude/scripts/check.sh` muet.

## Édition du paquet depuis un projet

Le paquet s'édite dans le projet, sous `.claude/vendor/my-ticket-workflow/` ou par ses liens. Un
commit touche le paquet ou le projet, jamais les deux : `git subtree push` extrait alors des
commits propres.

```text
projet ──subtree push──▶ branche du paquet ──fusion, tag vX.Y.Z──▶ main
projet ◀──subtree pull vX.Y.Z --squash──────────────────────────── main
```

1. Renvoyer l'édition vers une branche du paquet :

   ```sh
   git subtree push --prefix .claude/vendor/my-ticket-workflow \
     git@github.com:cordechasse/my-ticket-workflow.git <branche>
   ```

2. Dans le paquet : fusion dans `main`, entrée de `CHANGELOG.md`, `VERSION`, tag annoté `vX.Y.Z`
   poussé.
3. Dans le projet : § « Montée de version » vers `vX.Y.Z`. Jusque-là, `check.sh` signale le
   paquet modifié et pas encore renvoyé.

Une édition se teste dans une session neuve, lancée dans le worktree de la chore : `cd <worktree>`
puis `claude`. `claude --worktree` et `EnterWorktree` gardent les hooks, la status line et les
skills du checkout principal. Un projet d'essai vit hors du dossier scratchpad : Claude Code n'y
charge ni `CLAUDE.md` ni `.claude/rules/`.

Les autres projets tirent la version taguée à leur rythme.

## Licence

MIT, voir `LICENSE`.
