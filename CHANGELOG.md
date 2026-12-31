# CHANGELOG

Numéros au format `X.Y.Z`, fixés par la migration qu'une montée demande au projet :
- majeur : migration requise (clé de config obligatoire ou renommée, hook à déclarer, fichier
  local à écrire)
- mineur : ajout sans obligation
- correctif : aucun geste.

Chaque version a un tag annoté `vX.Y.Z`. Montée de version : README § « Montée de version ».

## 4.0.0 (2026-12-31)

### Changements
- `workflow/FORMAT.md` § « Epic » : le plan d'un chantier est la description de l'Epic (objectif,
  cible, règles, étapes à venir), et plus un artefact ou un fichier lié sous `## Plan`. Le contenu
  d'un enfant est dans sa fiche technique, un commentaire écrit à sa création. Un autre ticket qui
  change ce contenu ajoute un report. Deux enfants avancent en parallèle si leurs zones
  « Touche » n'ont rien en commun. Une étape trop grosse se divise au sein de l'Epic.
- Skill `epic-resume` : reprise d'un chantier par la clé de son Epic. Il montre les enfants
  ouverts, les étapes libres et les étapes bloquées, et crée après accord les enfants choisis.
  `ticket-start` et `ticket-resume` le suivent avec la clé d'un Epic.
- `ticket-close` d'un enfant d'Epic : contrôle « App livrable » avant la revue (base fusionnée,
  puis `test_sim` sur le scheme de l'app), refait avant l'intégration si la base a avancé ou si du
  code a été commité après la clôture. § « Étape suivante de l'Epic » : reports aux enfants
  ouverts, enfants des étapes libres créés avec leur fiche, description de l'Epic corrigée.
- `ticket-start` d'un enfant d'Epic : lit la description de l'Epic, la fiche et les reports, et
  signale une version contraire aux règles du chantier. `ticket-resume` signale chaque report pas
  encore traité.
- FORMAT § « Résolution d'une clé » : cas « Epic » et « clôture interrompue ». Une clôture commitée
  mais ni fusionnée ni poussée se reprend par `/ticket-close`, même après un `/clear`.
- Réouverture d'un ticket dont la branche existe encore : la branche est reprise, mise à jour
  depuis origin et sa base contrôlée. Pull request en attente : reprise ou arrêt, au choix.
- Adaptateurs `tracker-jira` et `tracker-github` : § « Reconnaître un Epic ». « Lister les
  enfants » rend les enfants ouverts seuls par défaut.

### Migration
1. `link.sh` crée le lien du skill `epic-resume`.
2. Pour chaque Epic en cours dont la description porte `## Plan` : réécrire la description au
   modèle de FORMAT § « Epic ». Les étapes sans enfant vont dans `## Étapes à venir`, avec leurs
   lignes « Touche » et « Attend ». Jusque-là, les skills annoncent « Epic à migrer », ne lisent
   pas son plan et ne créent aucun enfant.
3. Facultatif : ajouter une fiche technique en commentaire aux enfants ouverts. Sans fiche,
   `ticket-start` part du ticket seul.

## 3.11.1 (2026-12-29)

### Changements
- `scripts/worktree-derived-data.sh` : un DerivedData appartient au worktree dès que son
  `WorkspacePath` est sous la racine du worktree, et plus seulement quand il est son
  `*.xcodeproj`. Un `xcodebuild -derivedDataPath` lancé depuis un package y écrit le dossier de
  ce package : `ticket-close` ne proposait alors plus de supprimer ce DerivedData. Un worktree
  peut avoir plusieurs lignes. Le format de sortie ne change pas.

### Migration
Aucune.

## 3.11.0 (2026-12-18)

### Changements
- `workflow/FORMAT.md` § « Epic » : un enfant se crée seulement quand toutes les étapes qu'il
  attend sont faites, et plusieurs enfants ensemble seulement s'ils peuvent avancer en
  parallèle. La règle « un ou deux à l'avance » disparaît, sans plafond d'enfants ouverts. Le
  plan écrit ce que chaque étape attend (« attend : étapes 2 et 3 »). Sans mention, une étape
  attend la précédente. Étape faite : son enfant est au statut `a-livrer`, `dans-un-build` ou
  `fait`, et le ticket clos compte comme fait. Sans plan : une seule étape à la fois. Étape à
  plusieurs tickets : un enfant à la fois, sauf si le plan détaille ses tickets.
- `ticket-close` § « Étape suivante de l'Epic » : le point 4 signale un enfant créé avant une
  étape qu'il attend. Le point 5 retient toutes les étapes libres, et nomme l'étape qui bloque
  quand aucune ne l'est. Le formulaire du point 6 propose un enfant par étape libre (choix
  multiple), avec une version commune, et le point 7 les crée.
- `docs/WORKFLOW.md` § 3 « Epic et tickets enfants » et `docs/SKILLS.md` : règle et schéma
  alignés.

### Migration
Aucune obligation. Pour qu'un chantier avance en parallèle, son plan écrit ce que chaque étape
attend.

## 3.10.0 (2026-12-18)

### Changements
- `workflow/FORMAT.md` § « Epic » : un chantier long se découpe en un Epic et des tickets
  enfants, un par étape, créés un ou deux à l'avance. Le plan du chantier est le premier lien
  ou chemin sous `## Plan` de la description de l'Epic. § « Ticket » : l'enfant d'un Epic créé
  par `ticket-close` peut partir au backlog, sans version.
- Adaptateurs `tracker-jira` et `tracker-github` : § « Lire le parent » (Epic reconnu par le
  niveau du parent sous Jira, toute issue parente sous GitHub), « Lister les enfants » et
  « Modifier un ticket ». « Créer un ticket » accepte un parent.
- `ticket-close` § « Étape suivante de l'Epic », ticket seulement, avant le formulaire 5 : lit
  le parent et le plan, corrige le plan, réévalue les enfants ouverts pas encore démarrés,
  propose l'enfant suivant (première étape sans enfant, tant que l'Epic a moins de 2 enfants
  ouverts) et le crée après accord. Le plan modifié est republié après un « oui » quand c'est
  un artefact. Phase `clôture : epic`. Refus ou échec : la clôture continue.
- `ticket-start` § 5 « Exploration » : relit le plan de l'Epic d'un enfant, et note l'étape et
  les décisions qui la contraignent dans « Contexte » de `TICKET.md`.
- `docs/WORKFLOW.md` § 3 « Epic et tickets enfants », `docs/SKILLS.md` : entrées de
  `ticket-close` et `ticket-start`.

### Migration
Aucune obligation. Pour profiter de l'étape, la description d'un Epic porte son plan sous un
titre `## Plan`.

## 3.9.0 (2026-12-18)

### Changements
- Style `Sections` § « Réponse codée » : l'utilisateur peut répondre aux questions en texte par
  un code d'une ligne (`ABRo`), un caractère par question. `a`-`k` option, `r` recommandation,
  `o`/`n` oui ou non, `l` (`later`) reporter, `w` ou `?` (`what`) réexpliquer, sans distinction
  de casse, commentaire `<n>: <texte>`.
  Claude écrit `Lu : …` en tête de sa réponse, et repose les questions d'un code faux sans
  agir. Le code est facultatif, et les formulaires restent hors du code. Les mots `oui`, `non`,
  `ok`, `later`, `what` et `plus tard` restent du texte libre.
- Style `Sections` § « Questions » : une question oui ou non n'a plus d'options, `(o/n)` à la
  fin du titre, et une question posée par formulaire n'a pas de `Qn`. § « Repères » : options
  de `Option A` à `Option K`. § « Suite » : ligne `Reportée : …` hors session de ticket.
  Exemple avec une question oui ou non.
- `workflow/FORMAT.md` § « Conduite de session », point « Questions » : une question reportée
  s'écrit dans « Questions ouvertes » du Statut, avec son sujet, ou seule si elle n'en a pas.

### Migration
Aucune obligation. Le style se relit au démarrage d'une session.

## 3.8.0 (2026-12-10)

### Changements
- Skill `version-check` : vérifie une release assemblée avant son build staging
  (`/version-check X.Y.Z [--all | --flows]`). Il cherche un ticket qui en défait un autre, puis
  joue les flows Maestro sur la pointe de la release. Verdict 🔴 🟠 🟢 dans `report.json`, sous
  `<git-common-dir>/claude/version-check/X.Y.Z/`, repris tant que la pointe ne bouge pas. Un
  skill de build staging du projet peut l'appeler avec le mot `staging`.
- `scripts/version-candidates.rb` : liste les candidats en JSON. Ce sont les fusions résolues à
  la main (`--remerge-diff`), et les lignes ajoutées par un ticket puis retirées par un autre
  (`git log -S`). Les tickets B viennent du dernier tag staging, ou de toute la version avec
  `--all`. Le script signale aussi un tag prod de version inférieure absent de la release.
- Agent `version-check-couple` : juge un candidat `voulu`, `accidentel` ou `doute`.
- Clé facultative `maestro.flows_command` du schéma : commande des flows, avec les marqueurs
  `{udid}`, `{flow}` et `{report}`. Elle écrit un rapport JUnit par flow.
- `docs/SKILLS.md` : section `version-check` et ligne du tableau des skills.

### Migration
Aucune obligation. Sans `maestro.flows_command`, les flows sont « non vérifiés » et le verdict
reste 🟠 au mieux. Pour les jouer, la commande doit écrire `{report}/<flow>.xml`
(`maestro test --format=JUNIT --output=…`). Redémarrer Claude Code pour charger le skill et
l'agent.

## 3.7.0 (2026-12-08)

### Changements
- `ticket-close` : module `translations`, ticket seulement. Si `translations.rules` a un
  § « Termes du ticket », la clôture le suit après les commits du formulaire 4 et avant
  § « Clés retirées ». Les termes du ticket sont revus selon sa version, sûre seulement à la
  clôture (ticket déplacé, version numérotée depuis). « Traductions » de `TICKET.md` se lit dans
  le parent du commit de clôture. Chaque geste est fait après accord. Nouvelle phase
  `clôture : termes du ticket`.
- `docs/SKILLS.md` § `ticket-close` : schéma et ligne « Traductions » du tableau.

### Migration
Aucune obligation. Sans § « Termes du ticket » dans `translations.rules`, l'étape est sautée.

## 3.6.0 (2026-12-08)

### Changements
- `scripts/statusline.sh` : la taille du contexte de la session est le dernier segment de chaque
  forme de la ligne (`│ 142k tokens`), précédée de `⚠️` dès 200k tokens. Le nombre vient de
  `context_window.total_input_tokens` du JSON de Claude Code, arrondi au millier inférieur. Avant
  la première réponse, ou sans ce champ, le segment n'apparaît pas. Il n'est jamais tronqué.
- `docs/SKILLS.md` § « Status line » : segment du contexte.

### Migration
Aucune obligation. Une version de Claude Code sans `context_window` n'affiche pas le segment.

## 3.5.0 (2026-12-08)

### Changements
- `scripts/simulator-pool.sh` : un simulateur libre du pool s'appelle `<modèle> · Pool
  disponible` (`iPhone 16 · Pool disponible`), au lieu de `LIBRE`. Le modèle est le nom que
  `simctl` donne au type `simulator.device_type`. Le comptage et la purge reconnaissent un libre
  à la fin de son nom. Un type inconnu de `simctl` arrête `acquire` et `release` (code 1), mais
  pas `find`.
- FORMAT § « Nom court, onglet herdr et simulateur » et `docs/SKILLS.md` : nouveau nom des
  libres.

### Migration
Aucune obligation. Un ancien `LIBRE` n'est plus recyclé ni purgé par le script. Pour le garder
dans le pool : `xcrun simctl list devices | grep LIBRE` donne son udid, puis
`xcrun simctl rename <udid> "<modèle> · Pool disponible"`. Sinon, le supprimer. Une doc ou un
skill local qui cite `LIBRE` peut passer au nouveau nom.

## 3.4.0 (2026-12-07)

### Changements
- `output-styles/sections.md` : section finale `SUITE` à la place de `À DÉCIDER`, dans chaque
  réponse à sections, juste avant la ligne d'état. Ligne `À toi` en 4 cas (questions, geste
  sans question, Claude continue seul, rien à faire), questions reprises avec leurs options et
  leur recommandation, puis ligne `/clear`. Hors session, `/clear` est présente quand rien
  n'attend (🟢). La ligne d'état reste la dernière ligne.
- FORMAT § « Conduite de session » : partie « Suite » en dernier point de l'ordre d'une
  réponse, avec « À toi », les questions reprises, `/clear` et `ticket-close`. Le bloc de fin de
  lot garde Parcours, Changements et Tests.
- `ticket-start` (fin de démarrage), `ticket-resume` et `chore` : leurs lignes de fin passent
  dans « Suite ».
- `docs/SKILLS.md` : conduite de session décrite avec « Suite ».

### Migration
Aucune obligation. Un skill local qui cite « À décider », ou les lignes « À toi » et
« /clear » d'un bloc de fin, peut passer à « Suite ».

## 3.3.0 (2026-12-04)

### Changements
- `ticket-close` § « Clés retirées » : module `translations`, ticket seulement. Si le fichier
  `translations.rules` a ce §, Claude le lit, puis le suit après les commits du formulaire 4 et
  avant l'intégration. Chaque geste est montré, puis fait après accord. Un refus ou un échec ne
  bloque pas la clôture : il va dans le récapitulatif.
- `ticket-close` § « Paquet partagé » : il s'applique aussi à un ticket qui modifie le paquet.
  La cible est la base du ticket. Phase `clôture : clés retirées` ajoutée.
- FORMAT § « Session de chore », point « Paquet partagé » : un ticket dont le périmètre est le
  workflow, sur un sujet tranché, modifie le paquet sur sa branche, et sa clôture le publie.
- `docs/WORKFLOW.md` et `docs/SKILLS.md` : mêmes changements.

### Migration
Aucune. Sans § « Clés retirées » dans `translations.rules`, l'étape est sautée.

## 3.2.0 (2026-12-03)

### Changements
- `scripts/herdr-tab.sh` et `scripts/session-phase.sh` : option `--branch "<branche>"`, qui
  calcule le nom court depuis la branche (`<type>/` retiré, `CHORE_` devant pour une chore).
  Branche sans préfixe `<type>/` : code 1, une ligne sur stderr, jamais bloquant. La forme
  `"<nom>"` reste pour les skills de version et sans version.
- FORMAT § « Résolution d'une clé » : `/ticket-start <clé>` et `/ticket-resume <clé>` ont le
  même effet. Session en cours : reprise. Ticket clos : réouverture par `ticket-start` § 2.
  Rien : nouveau ticket.
- `ticket-resume` : argument `<slug>`, `<clé>` ou numéro seul, puis texte libre facultatif,
  traité comme la première demande après la reprise. Slug cherché aussi dans les worktrees.
- `ticket-start` : une clé en cours dans un autre worktree bascule sur `ticket-resume`.
- FORMAT § « Nom court, onglet herdr et simulateur », point « Chemin des scripts » : les skills
  appellent `herdr-tab.sh` et `session-phase.sh` par le dossier du skill (`<scripts>/`), cwd
  inchangé. Les scripts ont ainsi la version des skills, même sur une branche dont le paquet
  est plus ancien. Renommage et phase dans leur propre appel, sans commande git.
- `ticket-start`, `ticket-resume`, `chore`, `ticket-close`, `ticket-review`, `ticket-check` :
  appels `--branch`. `ticket-pause` renomme aussi l'onglet, sans phase.
- RULES § « Onglet herdr et phase » : scripts appelés par `<scripts>/`.
- `docs/SKILLS.md` : usage de `ticket-start` et `ticket-resume`, tableau des scripts.

### Migration
Aucune obligation. Un skill local qui appelle `.claude/scripts/herdr-tab.sh "<nom>"` continue
de marcher.

## 3.1.0 (2026-12-03)

### Changements
- `scripts/simulator-pool.sh` : pool des simulateurs dédiés, sous-commandes `find`, `acquire`
  et `release`. La prise réutilise le simulateur du nom court, sinon un `LIBRE` arrêté du type
  et du runtime du pool, renommé, sinon un neuf avec le certificat `simulator.root_cert`. La
  libération désinstalle l'app staging et renomme le simulateur `LIBRE`, ou le supprime au-delà
  de la limite. Un `LIBRE` d'un autre type ou runtime est supprimé.
- Clé facultative `simulator.max_free` : simulateurs libres gardés au plus, 2 par défaut.
- FORMAT § « Nom court, onglet herdr et simulateur » : pool décrit, commandes du script à la
  place de `simctl create` et `simctl delete`.
- `ticket-start`, `ticket-resume` et `ticket-close` : prise et libération par le script, coût
  affiché pour un simulateur recyclé ou neuf.
- `docs/SKILLS.md` : script dans le tableau des scripts, tableaux des skills mis à jour.

### Migration
Aucune obligation. Un simulateur dédié existant reste trouvé par son nom, et il entre dans le
pool à la clôture de son ticket. Pour garder plus de 2 libres, ajouter `simulator.max_free`.

## 3.0.0 (2026-12-02)

### Changements
- Style de sortie `output-styles/sections.md` : réponses en sections en gras, hiérarchie par
  listes, ordre du fait vers les questions, chaque option sous sa question, repères `Cn` et
  `Qn`, ligne d'état. Une option de verdict n'a ni « Pour » ni « Contre ».
- `scripts/setup-output-style.sh` : lien absolu de `~/.claude/output-styles/sections.md` vers le
  style du paquet, dans le checkout principal. Un fichier réel est sauvegardé, jamais supprimé.
- `check.sh` : signale un lien global du style absent ou mort.
- FORMAT § « Conduite de session », point « Ordre d'une réponse » : réponse courte, alerte,
  actions réalisées, choix contestables, contexte, questions, recommandations, à décider. Les
  questions `Q1`, `Q2`… repartent de 1 à chaque réponse, la recommandation suit les options.
  Le point « Sujet en tête » disparaît : `Sn` ouvre le contexte.
- `ticket-start` et `ticket-resume` : réponses dans cet ordre.
- README § « Style de sortie » : lien, activation, hook du numéro d'échange.
- `ticket-review`, règles des agents : numéros finaux des constats en chiffres seuls.

### Migration
Requise. Lancer `.claude/scripts/setup-output-style.sh` depuis le projet, ou l'ajouter à son
installation (`make setup`). Le style s'active dans les réglages de l'utilisateur
(`"outputStyle": "Sections"`, ou `/config`).

## 2.1.0 (2026-11-30)

### Changements
- `ticket-close`, formulaire 6 : case « rapport de revue », en fusion directe et en pull
  request. Elle affiche l'URL de chaque page privée et le dossier de travail de `ticket-review`,
  puis les supprime. Le journal `review-log.jsonl` reste. Sans URL, elle supprime le dossier
  seul. Relance de l'étape 8 : URL lue dans `TICKET.md` du parent du commit de clôture.
- `ticket-close`, exécution du formulaire 6 : la suppression du rapport passe avant le worktree,
  pour qu'un arrêt du nettoyage ne la saute pas. Les points suivants sont renumérotés.
- `ticket-close`, formulaire 6 : au-delà de 4 cases, deux questions « Git » et « Nettoyage ».
- FORMAT § « Fusion » : raison du `--no-ff` (commit de clôture, commits par lot, vue
  `--first-parent`).

### Migration
Aucun geste requis.

## 2.0.0 (2026-11-30)

### Changements
- Type `story` facultatif dans `tracker.types` : fonction nouvelle ou changée pour l'utilisateur.
  Sans lui, `task` couvre aussi les fonctions nouvelles.
- Chaque type de `tracker.types` est une table : `name` (nom dans le tracker, requis pour `bug`
  et `task`) et `build_state` (statut logique posé au build staging, `dans-un-build` par défaut,
  ou `fait`).
- RULES § « Statuts », point « Statut au build » : le skill de build staging pose le
  `build_state` du type du ticket. Un type absent de `tracker.types` est signalé et reste tel
  quel. Adaptateur GitHub : le build ferme l'issue d'un type en `fait`.
- `ticket-start` juge le type parmi les clés présentes de `tracker.types`. Préfixe de branche :
  `fix` pour un `Bug`, `feature` sinon. Reproduction pour un `Bug` seulement.
- `ticket-close` : une `Story` suit le modèle de commentaire d'une `Task`.
- `version-close` : un ticket ni `dans-un-build` ni `fait` est à reporter ou fermer par le lecteur
  pour un type en `dans-un-build`, par l'utilisateur sinon.

### Migration
Requise. Dans `.claude/workflow.yml`, chaque type devient une table :

```yaml
tracker:
  types:
    bug: { name: Bug }      # avant : bug: Bug
    task: { name: Task }    # avant : task: Task
```

Facultatif : `story: { name: Story }`, et `build_state: fait` pour un type que son build clôt.
`check.sh` signale l'ancienne forme (clé inconnue, `name` absente).

## 1.2.0 (2026-11-30)

### Changements
- Skill `ticket-review` : revue de code d'une branche de ticket ou de chore avant clôture. Agents
  choisis par déclencheurs et profondeur (`basse`, `normale`, `max`, table `auto` ou argument),
  build des fichiers Swift du diff, conformité au ticket, vérification de chaque constat par la
  session, sévérités 🔴🟠🟡🔵 et verdict.
- 10 agents `agents/review-*.md` (`qualite`, `exactitude`, `regression`, `concurrence`,
  `memoire-cpu`, `batterie`, `donnees-api`, `app-store`, `prompts`, `balayage`), modèle et effort
  dans leur frontmatter, règles communes dans `skills/ticket-review/regles-agents.md`. Chaque
  agent lit `.claude/review/<agent>.md` du projet s'il existe.
- Rapport privé en artefact : gabarit fixe `rapport.html` et `report.json` écrit par la session,
  republié à la même URL à chaque revue.
- Journal de rendement `<git-common-dir>/claude/review-log.jsonl`, une ligne par agent et par
  revue, synthèse proposée toutes les 10 revues.
- `ticket-close` délègue sa revue à `ticket-review`, et ne relance pas une revue à jour.
- FORMAT § « Frontmatter » : `last_review` et `review_report` dans `TICKET.md`.
- `link.sh` lie `agents/` sous `.claude/agents/paquet`. `check.sh` contrôle aussi les chemins
  cités par `.claude/review/*.md`.
- Clé facultative `review.sensitive_paths` (globs) : un fichier sous une zone sensible passe la
  revue en profondeur `max`.

### Migration
Aucun geste requis : `link.sh` de la montée crée le lien des agents. Facultatif : zones sensibles
dans `review.sensitive_paths`, spécialisation des agents dans `.claude/review/<agent>.md`.

## 1.1.0 (2026-11-27)

### Changements
- RULES § « Créer une release » : le bump remplace le seul numéro de chaque ligne de version, après
  une indentation éventuelle, et garde la suite de la ligne (`;`, commentaire). Un fichier peut
  porter plusieurs lignes de version (une par configuration de build), et chacune doit recevoir le
  nouveau numéro.
- `ticket-close` : le § « Liste pour le lecteur » de `translations.rules` peut fixer le titre, les
  colonnes et les clés de la liste des traductions du commentaire au lecteur. Sans lui, la liste
  garde son texte.
- FORMAT § « Notes » : le § « Ligne de Traductions » de `translations.rules` peut redéfinir le
  contenu d'une ligne de « Traductions » de `TICKET.md`. Sans lui, la ligne garde les textes de
  chaque langue.
- RULES § « Ticket sans modification de l'app » : la clé se cherche dans le sujet des commits
  seul, et `docs/`, `.claude/` et `maestro/` sont exclus. Un commit d'outillage, ou un autre ticket
  qui cite la clé, ne compte plus comme une modification de l'app.
- `setup_claude_memory.sh` crée le lien de la memory pour le CLI de Claude Code aussi, depuis le
  checkout principal, avec l'identifiant de projet calculé comme `check.sh`.
- `ticket-close` publie le paquet seulement quand son arbre diffère du dernier commit de squash
  du subtree : une chore qui tire seulement une version publiée n'a rien à publier.
- Exemples, prérequis et renvois de titres corrigés (README, FORMAT, RULES, `check.sh`,
  `statusline.sh`).

### Migration
Aucun geste requis. Pour le lien de la memory du CLI, relancer l'installation du projet (son
appel à `setup_claude_memory.sh`).

## 1.0.0 (2026-11-27)

### Changements
- Disposition à la racine : `skills/`, `workflow/`, `scripts/`, `hooks/`, `rules/`, `docs/`. Le
  paquet n'a plus de dossier `.claude/`.
- Intégration par `git subtree --squash` sous `.claude/vendor/my-ticket-workflow`, et liens
  relatifs depuis `.claude/` et `docs/` du projet. `sync.sh` et `.claude/workflow.lock` sont
  retirés.
- `.claude/settings.json` sort du paquet : le projet garde le sien, avec les entrées du README.
- `commit-msg-hook.sh` et `setup_claude_memory.sh` sont dans `scripts/`, donc sous
  `.claude/scripts/` du projet. `setup_claude_memory.sh` calcule la racine du projet par git.
- FORMAT § « Configuration » : règle « Contenu du paquet », aucune valeur d'un projet.
- `scripts/link.sh` crée les liens du projet d'après le contenu du paquet, et liste les écarts.
- `ticket-close` publie le paquet modifié par une chore avant sa fusion : `subtree push`, fusion
  et tag dans le dépôt du paquet, `subtree pull` du tag (FORMAT § « Session de chore »).
- `scripts/check.sh` contrôle l'installation : config contre `workflow/config-schema.yml`,
  adaptateurs, réglages, liens, memories, hook `commit-msg`, copie du paquet, fichiers locaux.
- `scripts/commit-msg-relay.sh` : hook `commit-msg` installé une fois dans le dossier des hooks,
  commun aux worktrees. Il lance le hook du paquet de la branche courante.
- Dépôt du paquet lu en HTTPS, poussé en SSH. Clés facultatives `package.url` et
  `package.push_url` pour un fork ou un essai.
- `ticket-close` publie une version calculée depuis le dernier tag du dépôt du paquet, vérifie que
  le tag n'existe pas, et pousse `main` et le tag ensemble (`push --atomic`).
- `hooks/ticket-detect.sh` signale en une ligne un lien du paquet manquant au démarrage.

### Migration
Depuis une copie installée par `sync.sh` :
1. Supprimer les copies du paquet, `.claude/scripts/sync.sh` et `.claude/workflow.lock`.
2. Sortir des dossiers liés chaque fichier local : un script local de `.claude/scripts/` va dans
   `scripts/` du projet, une règle locale reste dans `.claude/rules/`, hors de `paquet/`.
3. Ajouter le paquet : README § « Installation », étapes 1 et 5 (le relais vient au point 4).
4. Dans l'installation du projet, remplacer la copie de `scripts/commit-msg-hook.sh` par celle
   du relais (README § « Installation », étape 4).
5. Comparer `.claude/settings.json` aux entrées du README.
6. Lancer `.claude/scripts/check.sh` jusqu'à ce qu'il soit muet.
