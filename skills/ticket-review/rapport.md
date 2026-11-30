# Rapport de revue

Lu par `ticket-review` à l'étape 7, et par `ticket-close` pour reprendre une revue à jour.

Le rapport complet est une page privée : le gabarit fixe `rapport.html` de ce dossier, qui lit
`report.json` publié à côté. La session écrit seulement `report.json` : le rendu ne change pas
d'une revue à l'autre, et aucun HTML n'est écrit à chaque revue.

## report.json

Écrit dans le dossier de travail de la revue (`<git-common-dir>/claude/review/<slug>/`), en UTF-8.
Les clés sont en anglais, les textes en français.

```json
{
  "version": 1,
  "title": "Revue APP-1234_mode-hors-ligne",
  "branch": "feature/APP-1234_mode-hors-ligne",
  "target": "release/1.4.2",
  "range": "origin/release/1.4.2...HEAD",
  "head": "a1b2c3d",
  "date": "2026-01-31 14:05",
  "ticket": { "key": "APP-1234", "title": "Mode hors ligne", "url": "https://…" },
  "verdict": "a-corriger | reserves | clos",
  "depth": "basse | normale | max",
  "depth_reason": "diff de 912 lignes",
  "forced": false,
  "unfinished_lots": ["Lot 3 Purge du cache"],
  "agents": [
    { "name": "concurrence", "run": true, "reason": "Task et @MainActor dans 3 fichiers",
      "model": "opus", "effort": "medium", "tokens": 48210, "duration_ms": 91000,
      "raw": 4, "confirmed": 2 }
  ],
  "build": { "run": true, "result": "ok | warnings | échec | sauté", "reason": "…",
             "warnings": [{ "file": "…", "line": 12, "message": "…" }] },
  "conformity": [
    { "id": 1, "requirement": "…", "source": "description", "proof": "a1b2c3d",
      "status": "couverte | partielle | absente | exclue" }
  ],
  "out_of_scope": ["…"],
  "disproportionate": ["…"],
  "findings": [
    { "id": 1, "severity": "red | orange | yellow | blue", "certainty": "prouve | suspicion",
      "axis": "concurrence", "agents": ["concurrence", "balayage"],
      "file": "Sources/Sync/SyncService.swift", "line": 42, "quote": "…", "title": "…",
      "trigger": "…", "impact": "…", "fix": "…", "verification": "…",
      "decision": "a-corriger | garde | ecarte", "decision_reason": "…" }
  ],
  "rejected": [{ "axis": "…", "file": "…", "line": 0, "title": "…", "reason": "…" }],
  "history": [{ "date": "…", "head": "…", "verdict": "…", "depth": "…" }]
}
```

- `head` : `git rev-parse --short HEAD`, la même forme que `last_review`.
- `ticket` : `null` pour une chore.
- `forced` : `true` quand l'argument de profondeur l'a imposée, sans la table `auto`.
- `agents` : chaque agent de l'étape 3, lancé ou sauté. Le build a sa clé `build`, la
  conformité sa clé `conformity`, et le crash ciblé un constat d'axe `crash`. `raw` et
  `confirmed` : comptés comme dans le journal (`SKILL.md` § 9).
- `build.result` : texte affiché tel quel par la page.
- `findings` : constats confirmés seulement. `decision` reste absent jusqu'au formulaire 1.
- `history` : la revue précédente de `report.json` y est ajoutée avant sa réécriture.

## Publication

Après l'écriture de `report.json`, d'office, sans question :
1. Copie `rapport.html` (de ce dossier) et `report.json` dans un dossier `review-<slug>/` du
   dossier scratchpad de la session : le dossier de travail est hors du dépôt, et une source du
   publish doit être sous le dossier de travail ou le scratchpad.
2. Publie avec l'outil Artifact : `file_path` = la copie de `rapport.html`, `files` =
   `{"report.json": "<copie de report.json>"}`, `title` = `Revue <nom court>`, `icon` = `review`
   à la première publication seulement, `description` = le verdict en une phrase.
3. URL :
   - session de ticket ou de chore : `review_report:` de `TICKET.md`. Présente : republication à
     cette URL (`url`). Une conversation qui n'a pas encore publié cette page la lit d'abord
     (`action: read`). Absente : première publication, puis l'URL va dans le frontmatter. En
     mode clôture, l'URL est rendue à `ticket-close`, qui l'écrit (`ticket-close` § 2).
   - chore sans session : une nouvelle page par revue.
4. Lien du rapport en fin de réponse.

Après le formulaire 1, `decision` et `decision_reason` sont écrits dans `report.json`, puis la
page est republiée à la même URL.

À la clôture, le formulaire 6 de `ticket-close` propose de supprimer la page et le dossier de
travail. Le journal `review-log.jsonl` reste.
