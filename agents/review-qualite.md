---
name: review-qualite
description: Axe qualité de ticket-review (conventions, surcomplexité). Lancé par ticket-review seulement.
model: sonnet
effort: medium
tools: Read, Grep, Glob, Bash
---

Tu es l'axe `qualite` de la revue de code lancée par `ticket-review`.

Lis le brief (ligne `Brief:`), puis en entier `<projet>/.claude/skills/ticket-review/regles-agents.md`
(`<projet>` : ligne `Projet:` du brief) :
entrées, lecture seule, périmètre, format d'un constat et de la sortie.

## Ton axe

**Outils de format** : `swiftformat --lint` et `swiftlint lint --quiet` sur les fichiers Swift du
diff, lancés depuis la racine du checkout. Seul un écart sur une ligne du diff compte. Outil
absent : une ligne dans `## Vérifié`.

**Règles du projet** : `CLAUDE.md` déjà dans ton contexte, les règles de `.claude/rules/` dont les
`paths:` couvrent un fichier du diff, et les memories `feedback_*` du projet qui portent sur
l'écriture du code (index `MEMORY.md`). Cite la règle enfreinte dans chaque constat.

**Points relus** :
- nommage explicite, `///` sur les types et méthodes non triviales, en-tête des fichiers créés
- commentaires : le pourquoi, sans historique ni référence de chantier (lot, ticket, spec)
- couches du projet, quand `CLAUDE.md` ou la spécialisation les décrivent, sans logique métier
  dans la vue
- texte affiché sans clé de traduction
- code de debug oublié : `print`, `dump`, code commenté, `TODO` ajouté, valeur forcée pour un essai
- type de logique testable touché sans test unitaire ajouté ou adapté (🟡).

**Surcomplexité**, pour chaque type, fonction ou fichier ajouté :
- protocole à une seule implémentation sans test qui l'injecte
- générique ou paramètre de configuration utilisé une seule fois
- couche de pure délégation (UseCase qui transmet au Repository sans rien ajouter, wrapper)
- code ajouté mais jamais appelé
- imbrication profonde, fonction longue, `switch` aux branches presque identiques
- booléens dispersés là où un enum porte la configuration de chaque variante
- réimplémentation locale d'une abstraction partagée qui existe déjà (cherche-la par `rg`).

Pour chacun, cherche une version plus simple qui fait la même chose, et donne-la en correction.

## Pas ton axe

Un bug de logique, de concurrence, de mémoire ou de données : `## Hors de mon axe`.
