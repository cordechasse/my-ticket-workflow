---
name: version-check
description: Vérifie une release assemblée avant son build staging. Cherche un ticket qui en défait un autre (script git, puis un agent par candidat) et joue les flows Maestro sur sa pointe. Verdict 🔴 🟠 🟢 et report.json, repris tant que la pointe ne bouge pas. À utiliser avant un build staging, ou pour contrôler une version en cours.
argument-hint: "X.Y.Z [--all | --flows] [staging : appel du skill de build]"
effort: high
---

# version-check

Langue : français pour chaque texte visible, du premier au dernier message (FORMAT § « Langue »).

Lis, depuis la racine du dépôt, `.claude/workflow/RULES.md` § « Versions », § « Checkout d'une
branche », § « Confirmation des numéros », § « Onglet herdr et phase », et
`.claude/workflow/FORMAT.md` § « Configuration », § « Nom court, onglet herdr et simulateur ».

Chaque ticket a été revu seul par `ticket-review` avant sa fusion. Personne ne relit la release
assemblée. Ce skill ne refait pas de revue de code. Il cherche 2 risques :
- un ticket B qui défait le travail d'un ticket A : fusion résolue à la main, lignes de A
  retirées par B
- une régression des parcours clés : les flows Maestro, joués sur la pointe de la release.

Il n'écrit rien dans git ni dans le tracker. Ses fichiers de travail sont hors du dépôt.

**Arguments** : `X.Y.Z`, puis `--all` pour juger toute la version. Sans `--all`, les tickets B
sont ceux fusionnés depuis le dernier build staging (`version-candidates.rb`, en-tête). `--flows`
rejoue les seuls flows rouges de `report.json`, ou tous les flows s'il n'y en a aucun, par
exemple après une correction du réseau : il ignore le verdict à jour et garde les candidats jugés
de `report.json`. Sans `report.json` sur le même `head`, l'argument
est ignoré, et une ligne annonce la vérification complète. Le skill de build staging l'appelle
avec le mot `staging` en plus : mode staging, décrit à l'étape 5.

**Onglet et phase** (RULES § « Onglet herdr et phase ») : action `version-check`, version
confirmée à l'étape 1. Étapes 1 à 4 : `préparation`, `candidats`, `contrôles`, `verdict`. En mode
staging, ni onglet ni phase : la phase reste celle du skill appelant.

**Modules** : `maestro` absent, pas de flows (étape 3), et le verdict porte sur les candidats
seuls. `simulator` absent, les flows se jouent sur le simulateur des defaults MobileBuildMCP
(`session_show_defaults`), démarré.

## 1. Préparer

1. Version : l'argument. Sans argument, formulaire (RULES § « Confirmation des numéros ») avec
   les releases ouvertes (`git branch -r --list 'origin/release/*'`), la plus haute en premier.
2. `git fetch --prune --tags --force origin`. `origin/release/X.Y.Z` absente : arrêt.
3. `<dir>` : le checkout où `release/X.Y.Z` est extraite (RULES § « Checkout d'une branche »).
   Extraite nulle part : arrêt, avec les 2 façons de l'extraire, au choix de l'utilisateur :
   `git worktree add ../<dépôt>-release-X.Y.Z release/X.Y.Z` (branche locale créée d'abord si
   besoin : `git branch --track release/X.Y.Z origin/release/X.Y.Z`), ou `git switch` dans un
   checkout propre.
4. Contrôles de `<dir>`, arrêt au premier refus :
   - working tree propre (`git -C <dir> status --short`)
   - `HEAD` égal à `origin/release/X.Y.Z`. En retard : `git -C <dir> pull --ff-only` à faire. En
     avance : push à faire. Les candidats se lisent sur `origin`, les flows sur `<dir>` : les 2
     doivent porter le même commit.
5. Dossier de travail : `<git-common-dir>/claude/version-check/X.Y.Z/`
   (`git rev-parse --path-format=absolute --git-common-dir`).
6. **Verdict à jour**, hors `--flows` : `report.json` du dossier de travail, avec `head` égal
   au `HEAD` de `<dir>`, et `all` à `true` si l'argument `--all` est donné. Une ligne l'annonce (verdict,
   date, `head` court), puis l'étape 5 sans rien relancer.

## 2. Candidats

`--flows` : `range`, `missing_prod_tags`, `candidates`, `all` et `flows.results` repris de
`report.json`, sans script ni agent. Puis l'étape 3, flows seuls.

```bash
ruby .claude/scripts/version-candidates.rb origin/release/X.Y.Z [--all] > <travail>/candidates.json
```

Code 1 : arrêt, avec la ligne de stderr. Sortie :
- `head`, `range` : `start` (commit `chore(release): X.Y.Z`), `from` (début de la plage de B),
  `to`
- `missing_prod_tags`
- `resolutions` : `merge`, `subject`, `files`
- `pairs` : `a`, `b`, `file`, `lines`, `moved`, `revert`.

- `missing_prod_tags` non vide : le tag prod de la plus haute version publiée inférieure n'est pas
  dans la release. Un hotfix publié manque à la version : 🔴, sans agent.
- `pairs` regroupés par couple (A, B), avec leurs fichiers. Un couple dont chaque fichier a
  `revert: true` est `voulu` sans agent : B annule A par un revert explicite.
- Chaque autre couple et chaque résolution est un candidat, jugé par un agent.

Aucun candidat : aucun agent.

## 3. Contrôles en parallèle

**Flows**, module `maestro`, lancés en premier : ce sont les plus longs (15 à 20 min pour 10
flows).

1. Commande : `yq '.maestro.flows_command' .claude/workflow.yml`. Absente : flows « non vérifiés »,
   raison « clé maestro.flows_command absente ».
2. Simulateur, module `simulator` : `.claude/scripts/simulator-pool.sh acquire "CHECK_X.Y.Z"`,
   depuis la racine du dépôt de la session, sans question : il est rendu au pool à l'étape 4.
   Une ligne l'annonce, avec son coût (recyclé : aucun disque, neuf : environ 3 Go). Puis
   `xcrun simctl boot <udid>` (« already booted » ignoré) et `xcrun simctl bootstatus <udid> -b`.
   Erreur du pool : flows « non vérifiés », avec la ligne de stderr.
3. Premier passage, en tâche de fond : la commande, `{udid}` remplacé par l'udid, `{flow}` par
   rien, `{report}` par `<travail>/flows/1`, dossier vidé d'abord.

   ```bash
   (cd <dir> && <commande>) > <travail>/flows-1.log 2>&1; echo "exit=$?" >> <travail>/flows-1.log
   ```

   `--flows` avec des flows rouges dans les résultats repris (`replay` à `fail`) : ce passage joue
   chaque flow rouge seul, `{flow}` = son nom, à la suite dans le même log. Les autres flows
   gardent leur résultat repris. Sans flow rouge repris, ce passage joue tous les flows.

4. Résultat de chaque flow : `<travail>/flows/1/<flow>.xml`. Un `<testcase>` avec `<failure>` ou
   `<error>` : rouge, sinon vert.
5. Rejeu : chaque flow rouge, seul, `{flow}` = son nom, `{report}` = `<travail>/flows/2`. Rouge
   au rejeu : flow rouge. Vert au rejeu : flow vert, « vert au rejeu » noté dans le rapport.
   Le rejeu écarte un échec passager (réseau staging, simulateur lent) : un 🔴 sur un seul
   échec arrêterait le build pour rien.
6. Non vérifiés : aucun rapport, ou commande en échec (`exit` non nul) sans flow rouge dans les
   rapports. Raison : les 10 dernières lignes du log. Aucun `.xml` dans `{report}` : la raison
   commence par « aucun rapport écrit : la commande a échoué avant les flows, ou son script
   ignore `{report}` ». Un checkout plus ancien que la clé joue les flows sans écrire de rapport.

**Agents**, pendant les flows : un par candidat, tous dans un seul message, en arrière-plan.
`subagent_type` `version-check-couple`, avec ce message :

```text
Checkout: <dir>
Version: X.Y.Z
Pointe: <head>
Début: <range.start>
Candidat:
<JSON du couple { "a", "b", "files": [{ "file", "lines", "moved", "revert" }] } ou de la résolution>
```

Notes de chaque notification gardées pour le rapport : `subagent_tokens`, `duration_ms`.

**Vérification** : la session relit les preuves de chaque `accidentel` à la pointe (lignes
citées, absence du comportement). Une preuve fausse ou incomplète : `doute`, avec sa raison. Un
agent sans ligne `Verdict :` donne `doute`, raison « agent sans verdict ».

## 4. Verdict

Simulateur pris à l'étape 3 : `.claude/scripts/simulator-pool.sh release <udid>`, en tâche de
fond, dès que les flows sont finis. Même chose à chaque arrêt après la prise.

Verdict global, le plus fort l'emporte :
- 🔴 : un candidat `accidentel`, un flow rouge au rejeu, ou un hotfix publié absent
- 🟠 : un candidat `doute`, ou des flows « non vérifiés » : un contrôle qui n'a pas tourné ne
  donne jamais 🟢
- 🟢 : sinon.

`report.json` dans le dossier de travail, réécrit à chaque vérification :

```json
{
  "version": "X.Y.Z", "date": "YYYY-MM-DD HH:MM", "head": "<sha>", "all": true,
  "range": { "start": "<sha>", "from": "<sha>", "to": "<sha>" }, "missing_prod_tags": [],
  "candidates": [{ "kind": "pair|resolution", "a": "<A>", "b": "<B>", "merge": "<sha>",
                   "files": ["…"], "verdict": "voulu|accidentel|doute", "reason": "…",
                   "tokens": 0, "duration_ms": 0 }],
  "flows": { "status": "ok|rouge|non vérifié", "reason": "…",
             "results": [{ "flow": "…", "first": "pass|fail", "replay": "pass|fail|null" }] },
  "verdict": "rouge|orange|vert"
}
```

`a` et `b` pour un couple, `merge` pour une résolution. `date` : lue par
`date '+%Y-%m-%d %H:%M'` à l'écriture du rapport, jamais déduite de la conversation, car elle
date le verdict repris.

Réponse dans le terminal :
- verdict global et sa raison en une ligne, puis `head` court et plage
- candidats : `| # | Candidat | Fichiers | Verdict | Raison |`, `accidentel` en premier
- flows : `| Flow | 1er passage | Rejeu |`, ou la ligne « non vérifiés » et sa raison
- hotfix absent : son tag
- agents : nombre, tokens et durée totale.

Sortie d'un `accidentel` : la correction se fait dans un ticket, jamais sur la release.
`/ticket-start <A>` rouvre le ticket dont le travail est perdu, sinon un nouveau ticket.

## 5. Suite

Efface la phase (`session-phase.sh --clear`), hors mode staging.

**Mode staging** : pas de formulaire. Le skill rend la main au skill de build staging avec le
verdict, le `head` vérifié et le chemin de `report.json`. Le formulaire sur 🔴 est le sien.

**Lancé seul** : pas de formulaire. « Suite » donne la sortie de chaque `accidentel`, et la
relance : `/version-check X.Y.Z` après une correction fusionnée dans la release, ou
`/version-check X.Y.Z --flows` pour rejouer les flows rouges après une correction de l'environnement
(réseau, simulateur).
