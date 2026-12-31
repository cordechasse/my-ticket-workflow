---
name: epic-resume
description: Reprend un chantier par la clé de son Epic. Montre les enfants ouverts, les étapes libres et les étapes bloquées avec leur raison, crée après accord les enfants des étapes libres choisies, avec leur fiche, puis propose /ticket-start. Sans branche, sans code, sans session. Cas d'usage : Epic neuf ou tout juste migré, enfant refusé ou non créé à une clôture, choix du prochain ticket d'un chantier.
argument-hint: "<clé de l'Epic>"
disable-model-invocation: true
effort: high
---

# epic-resume

Langue : français pour chaque texte visible, du premier au dernier message (FORMAT § « Langue »).

Lis d'abord, depuis la racine du dépôt, `.claude/workflow/FORMAT.md` et `.claude/workflow/RULES.md`, puis la config et l'adaptateur `tracker-<tracker.provider>` (FORMAT § « Configuration »). Schéma, définitions et modèles de texte : FORMAT § « Epic ». Ce skill ne les répète pas.

`ticket-start` et `ticket-resume` suivent ce skill quand leur clé est celle d'un Epic (FORMAT § « Résolution d'une clé »). Un Epic n'a ni branche, ni code, ni session : rien n'est écrit dans git.

**Onglet et phase** (RULES § « Onglet herdr et phase », point « Skill sans version ») : `<action>` = `epic-<clé>`, posé dès l'Epic reconnu. Étapes : `lecture`, `enfants suivants`.

## 1. Epic

Clé prise dans `$ARGUMENTS`, sinon demandée. Adaptateur § « Reconnaître un Epic » :
- pas un Epic : dis-le, propose `/ticket-resume <clé>`, et arrête-toi
- Epic à migrer : une ligne le dit, et le skill s'arrête.

## 2. Lecture

Phase : `lecture`.

- la description de l'Epic
- les titres des enfants, clos compris, puis les enfants ouverts avec leur statut, leur version, leur fiche et leurs reports (adaptateur § « Lister les enfants », § « Lire les commentaires »)
- la session de chaque enfant ouvert (FORMAT § « Résolution d'une clé », point 1) : le dossier de son worktree, s'il y en a un.

## 3. État

Deux tableaux, puis les lignes utiles :
- enfants ouverts : clé, titre, statut, version, dossier de sa session
- étapes à venir, dans l'ordre de l'Epic : titre, `libre`, `bloquée` ou `déjà créée`, et la raison (étape, enfant ou zone attendus, clé de l'enfant du même titre)
- Epic à clore, avec « Fini quand » à vérifier.

Aucune étape libre ni déjà créée : passe à l'étape 5.

## 4. Enfants suivants

Phase : `enfants suivants`.

FORMAT § « Epic », point « Création d'un enfant », pour chaque étape libre. Sources de la fiche : la ligne de l'étape, `## Cible`, `## Règles`, `## Références`, et le message de clôture de chaque enfant qu'elle attendait (FORMAT § « Retrouver un ticket clos »). Le code n'est pas exploré : `ticket-start` le fera. Un fait absent de ces sources est écrit comme inconnu. Versions proposées : versions du tracker et versions publiées, lues avant le formulaire (RULES § « Lire l'état »).

Textes en entier dans la réponse, avec chaque ligne de la description de l'Epic qui change, texte actuel et texte nouveau. Puis un formulaire :
- les enfants à créer (choix multiple), recommandés sauf écart avec `## Règles`
- leur version
- étape déjà créée : son retrait de la liste.

Une retouche passe par « Other » : textes remontrés, puis formulaire reposé. Accord : écritures dans l'ordre de FORMAT, une seule pour la description de l'Epic (FORMAT § « Epic », point « Écriture simultanée »). Refus : rien n'est écrit. Échec d'une écriture : une ligne avec sa raison, et le reste continue.

## 5. Fin

Efface la phase (`session-phase.sh --clear`), à cette étape et à chaque arrêt.

Réponse dans l'ordre de FORMAT § « Conduite de session », point « Ordre d'une réponse » : enfants créés avec leur clé, écritures refusées ou en échec, puis « Suite » avec la commande de chaque enfant ouvert : `/ticket-start <clé>` sans session, `/ticket-resume <clé>` avec une session. Le skill ne démarre aucun ticket.
