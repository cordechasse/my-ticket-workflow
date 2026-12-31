---
name: ticket-close
description: Clôture un ticket ou une chore. Rejeu des flows Maestro de reproduction d'un bug, revue avant clôture par ticket-review si elle n'est pas à jour (agents, build, conformité à la demande du ticket et à ses commentaires), pourquoi durable en commentaires de code, synthèse dans le commit qui supprime docs/tickets/<slug>/, commentaire au lecteur validé, app entière prouvée livrable, reports, enfants suivants et description de l'Epic pour l'enfant d'un Epic, fusion --no-ff sur la base contrôlée avec la version du ticket, push avec passage au statut à livrer, suppression du worktree, des branches, du simulateur dédié et du rapport de revue.
argument-hint: "[session]"
disable-model-invocation: true
effort: high
---

# ticket-close

Langue : français pour chaque texte visible, du premier au dernier message (FORMAT § « Langue »).

Lis d'abord, depuis la racine du dépôt, `.claude/workflow/FORMAT.md` et `.claude/workflow/RULES.md`.

À la clôture, le dossier du ticket disparaît. Ce qui doit survivre va là où on le relira :
- le pourquoi qui contraint le code : commentaires de code
- la synthèse pour les développeurs : message du commit de clôture
- ce que le lecteur doit savoir : commentaire du ticket.

Le reste se retrouve dans l'historique git (FORMAT § « Retrouver un ticket clos »).

Branche `chore/` (FORMAT § « Session de chore ») : cible `develop`, ni tracker ni commentaire au lecteur. Les releases ouvertes recevront `develop` quand une session les touchera (RULES § « Rôle de `develop` »).
- Avec un dossier de session : toutes les étapes, avec ces écarts. Étape 1 : cible `develop`, sans lecture du tracker ni des versions publiées, et reproduction sautée. Étape 2 : conformité sans tracker (§ « Chore »). Étape 4 : sujet sans clé. Étape 5, formulaire 3 et points du commentaire au lecteur de l'audit : sautés. § « Étape suivante de l'Epic » : sautée. Étape 8 : la pull request ne publie aucun commentaire, et le push de `develop` du formulaire 6 n'écrit rien dans le tracker.
- Sans dossier de session (chore démarrée à la main, ou relance après un arrêt dans § « Paquet partagé ») : l'étape 0 est sautée, l'étape 1 se limite à la cible et au working tree, l'étape 2 à la revue sans conformité (§ « Chore »), puis § « Paquet partagé » si la chore modifie le paquet, puis l'étape 8.

Branche de chore ou de ticket qui modifie le paquet partagé (FORMAT § « Session de chore », point « Paquet partagé ») : § « Paquet partagé », à la fin de l'étape 7.

Branche de ticket sans dossier de session, au premier cas trouvé :
- Clôture interrompue, commit de clôture déjà fait (`git log --full-history --diff-filter=D --format='%h %s' origin/<base>..HEAD -- docs/tickets/` non vide, `<base>` selon RULES § « Base d'une branche a posteriori »). Commit déjà sur `origin/<branche>` : la branche est partie en pull request, une ligne le dit, et le skill s'arrête, sauf si l'utilisateur demande de continuer. Commit absent de `origin/<branche>`, ou demande de continuer : étape 0 sautée, étape 1 limitée à la cible et au working tree, étapes 2 à 6 et formulaire 4 sautés. La clôture reprend aux sections de l'étape 7 qui suivent le formulaire 4, puis à l'étape 8. Commentaire au lecteur perdu avec la conversation : étape 5 et formulaire 3 refaits, sources lues dans le parent du commit de clôture (FORMAT § « Retrouver un ticket clos »).
- L'analyse a conclu que l'app n'est pas en cause : § « Clôture sans correctif ».
- Sinon : rien à clôturer, propose `/ticket-start`, et arrête-toi.

Six formulaires (AskUserQuestion) jalonnent la clôture, plus celui de prise du simulateur dédié quand le rejeu de l'étape 1 le demande, celui du paquet partagé pour une branche qui le modifie, ceux de l'enfant d'un Epic (fusion de la base à l'étape 1, reports, enfants suivants, description de l'Epic), et ceux de la pause de l'étape 0. Chacun vaut accord pour ce qu'il affiche, et rien de plus.

**Onglet** : dès la session trouvée (étape 0), avant tout formulaire, dans son propre appel, `<scripts>/herdr-tab.sh --branch "<branche>"`, avec le `branch:` de la session (FORMAT § « Nom court, onglet herdr et simulateur »). La première phase de la clôture passe la même branche : `session-phase.sh "<phase>" --branch "<branche>"`.

**Phase** (FORMAT § « Phase dans la status line ») : au début des étapes 0 à 7, écris la phase de l'étape : `clôture : pause` (seulement si la pause a lieu), `clôture : état des lieux`, `clôture : revue`, `clôture : commentaires de code`, `clôture : message de clôture`, `clôture : commentaire au lecteur`, `clôture : audit`, `clôture : commits`, `clôture : termes du ticket` (§ « Termes du ticket », s'il a lieu), `clôture : clés retirées` (§ « Clés retirées », s'il a lieu), `clôture : epic` (§ « Étape suivante de l'Epic », une fois l'Epic trouvé), puis `clôture : paquet` (§ « Paquet partagé », s'il a lieu). Efface-la (`session-phase.sh --clear`) :
- au début de l'étape 8, avant `ExitWorktree` : la fusion et le nettoyage suivent leurs formulaires, sans phase
- à chaque arrêt avant l'étape 8, quelle qu'en soit la cause. Par exemple : commit de la pause refusé, écart de cohérence, formulaire refusé, « Corriger plus tard », « Annuler », arrêt demandé par l'utilisateur
- quand « Corriger maintenant » rend la main pour corriger, avec ou sans lot « Revue de clôture » : la relance de la clôture réécrit la phase
- dans « Clôture sans correctif », avant `ExitWorktree`.

## 0. Pause si TICKET.md est en retard

Session : `$ARGUMENTS`, sinon celle de la branche courante, sinon la liste des tickets en cours (`docs/tickets/*/TICKET.md` de ce checkout et de chaque worktree). Trouvée dans `docs/tickets/*/STATE.md` seulement : ancien format, propose `/ticket-resume`, qui le convertit, et arrête-toi.

`TICKET.md` est en retard sur le travail dans l'un de ces cas :
- `git status --short -- docs/tickets/<slug>/` le montre modifié
- `git log -1 --format=%h -- docs/tickets/<slug>/TICKET.md` donne son dernier commit, et `git log --oneline <hash>..HEAD` n'est pas vide.

En retard : invoque `ticket-pause`, sans son rappel final sur `/clear`. Tu refuses le commit de `TICKET.md` : la clôture s'arrête, car `git rm` refuse un fichier modifié et le parent du commit de clôture doit garder le dernier état (FORMAT § « Retrouver un ticket clos »). Un commit de code refusé reste un reste à faire de l'étape 1.

## 1. État des lieux

1. Lis `TICKET.md` en entier.
2. Reste à faire, s'il y en a :
   - working tree sale (repo et `related_repos`)
   - raison de « Clôture : pas encore » dans « Statut », questions ouvertes
   - lots sans `✓` dans « Lots »
   - tests manuels non cochés ou KO
   - module `translations` : traductions « à traduire » (FORMAT § « Traductions »).
3. Cible d'intégration :
   - ticket : champ `ticket:` de `TICKET.md`, sinon la clé du nom de branche
   - état git, tracker et versions publiées (RULES § « Lire l'état »), version du ticket
   - cible = base de la branche a posteriori (RULES § « Base d'une branche a posteriori »)
   - cohérence (RULES § « Cohérence base et version à l'intégration ») : un écart arrête la clôture avant toute écriture, avec l'écart expliqué et les sorties de RULES. Une sortie que le skill sait faire (création de la release, fusion entre branches longues) se propose dans un formulaire, puis le contrôle reprend. Sinon, la clôture reprendra une fois l'écart réglé.
4. App livrable, enfant d'un Epic seulement (adaptateur § « Lire le parent »), avant la reproduction et la revue, qui lisent ainsi le code fusionné :
   - working tree sale : arrêt, le travail se commite d'abord
   - branche en retard sur sa base : fusion proposée dans un formulaire (RULES § « Mise à jour d'une base », point 2). Refus ou conflit non résolu : arrêt
   - `session_set_defaults` (`projectPath` du worktree), puis `test_sim` de MobileBuildMCP sur le scheme de l'app, seul dans son appel : il compile l'app entière et joue son plan de test
   - build en échec ou test rouge : arrêt de la clôture, échecs présentés. Vert : le formulaire 1 le dit.
5. Reproduction (FORMAT § « Flows de reproduction »), d'après le dossier `maestro/` et la section « Reproduction » de « Tests » :
   - flows présents : simulateur du rejeu (FORMAT § « Nom court, onglet herdr et simulateur »). Module `simulator` : simulateur dédié trouvé par `find`, il est réutilisé. Absent : formulaire de prise par `acquire`, coût affiché (recyclé ou neuf, build complet du worktree, certificat `simulator.root_cert`, mise en route de la memory `reference_dedicated_simulator`). Refus : rejeu non fait. Puis `session_set_defaults` (`projectPath` du worktree, `simulatorId` du simulateur du rejeu), `build_run_sim` de la branche et rejeu de chaque flow. Résultat par flow : vert, ou étape en échec et observation.
   - sans flow (non reproduit ou sauté) : les 3 lignes sont reprises (raison, constat, test unitaire rouge).
   - ni flow ni lignes « sans flow » : rien à rejouer. Pour un ticket `Bug` (session plus ancienne que la reproduction), une ligne le dit.
   - test unitaire du correctif (FORMAT § « Flows de reproduction », point « Tests unitaires ») : présent dans « Tests », ou `Sans test unitaire` avec sa raison.

   Sont des restes à faire : un flow rouge, le rejeu non fait, le bug non reproduit, un test unitaire rouge encore « à écrire », un correctif sans test unitaire ni raison. Une reproduction sautée sur accord n'en est pas un.

## 2. Revue

La revue contrôle le travail de la branche avant toute écriture de clôture : bugs par des agents spécialisés, warnings du build, conformité à la demande. Elle vit dans le skill `ticket-review`.

Revue sautée : un lot de « Lots » sans `✓`. Le code est incomplet, le formulaire 1 le dit.

**Revue à jour** (`ticket-review` § 8) : `last_review` dans `TICKET.md`, aucun fichier hors de `docs/tickets/<slug>/` changé depuis, et `report.json` du dossier de travail de la revue avec `head` égal à `last_review`. La clôture reprend son verdict, ses constats et leurs décisions, sans relancer d'agent. Une ligne l'annonce, avec le lien `review_report`. La session refait la conformité (`ticket-review` § 5, « Conformité »), car le ticket a pu changer depuis la revue. Les commentaires du ticket, lus pour cela, servent aussi à l'étape 5 (adaptateur § « Lire les commentaires »). Une exigence devenue partielle ou absente compte comme un 🟠 dans le verdict repris.

Sinon : invoque `ticket-review` avec `clôture` et la session. La revue rend son verdict, ses tableaux, le hash revu et le lien du rapport, sans formulaire, et n'écrit rien dans `TICKET.md`. Les commentaires du ticket qu'elle a lus servent à l'étape 5.

### Formulaire 1

La réponse affiche l'état des lieux, puis le verdict et les tableaux de la revue (`ticket-review` § 7). Un constat que l'utilisateur a déjà gardé en l'état (formulaire 1 de `ticket-review`) est marqué ainsi : il va dans « Non fait » sans nouvelle question.

**Formulaire 1** : session, ticket, cible, résultat du rejeu, reste à faire, verdict, nombre d'exigences non couvertes et de constats par sévérité. La recommandation suit le verdict. Options :
- **Corriger maintenant** : les constats deviennent le lot « Revue de clôture ». La session le conduit (FORMAT § « Conduite de session ») : début de lot, diff, test par l'utilisateur, commits. Puis elle relance la clôture à l'étape 0.
- **Corriger plus tard** : le lot est écrit, puis `ticket-pause`. La clôture s'arrête, `/ticket-resume` reprendra le lot.
- **Clôturer** : reste à faire, exigences non couvertes et constats vont dans « Non fait ». Revue lancée dans cette clôture : le frontmatter de revue est commité avant l'étape 7 (paragraphe suivant).
- **Annuler**.

Par « Other », l'utilisateur nomme les constats à corriger. Les autres sont écartés, avec la raison qu'il donne. Sans constat ni exigence non couverte : clôturer ou annuler.

Après la réponse : décisions écrites dans `report.json` et rapport republié (`ticket-review`, `rapport.md`), puis journal (`ticket-review` § 9) si la revue a tourné dans cette clôture. Lot « Revue de clôture » au format de `ticket-review` § 8.

**Frontmatter de revue**, revue lancée dans cette clôture : `last_review: <hash revu>` et `review_report: <URL>` écrits dans `TICKET.md` (FORMAT § « Frontmatter »). Avec « Clôturer », `TICKET.md` est commité seul avant l'étape 7, `docs(ticket): revue sur <hash revu> #<clé>`, car le `git rm -r` de l'étape 7 refuse un fichier modifié. Le formulaire 1 vaut accord pour ce commit : son option le dit (FORMAT § « Commits »). Avec « Corriger maintenant » ou « Corriger plus tard », le frontmatter part avec le commit du lot ou de la pause.

### Chore

- Avec un dossier de session : la conformité de `ticket-review` compare le diff à « Objectif et périmètre » et aux sujets tranchés de `TICKET.md`, sans tracker. Le reste de l'étape s'applique, lot « Revue de clôture » compris.
- Sans dossier de session : `ticket-review` sans conformité, toujours relancée (pas de `last_review`). Formulaire 1 : corriger maintenant (sans lot, puis relance de la clôture), intégrer quand même, ou annuler.

## 3. Commentaires de code

Passe en revue les sujets tranchés et non remplacés de « Sujets analysés », et les « Pièges » de « Notes ». Garde ceux qui restent vrais après le ticket, contraignent le code futur, et dont le pourquoi ne se lit pas dans le code.

Pour chacun, un commentaire là où un développeur, ou une session future, risquerait de défaire le choix. Il donne le pourquoi en absolu, dans le contexte de l'app, sans `Sn`, `D-0xx`, lot, scénario ni renvoi à la spec ou au ticket. Rien quand le code ou un commentaire existant le dit déjà.

**Formulaire 2** : liste (fichier, symbole, commentaire) à valider. Une décision sans place dans le code va dans le message de clôture.

## 4. Message de clôture

Au format de `docs/COMMITS.md` :

```
docs(ticket): clôture, <sujet> #<clé>

<Résumé, 3 à 5 lignes : objectif, ce qui a été livré>

Décisions :
- <sujet tranché> : <pourquoi en une phrase>

Non fait / reporté :
- <reste à faire, questions ouvertes, « À ne pas oublier », risques restants, tests manuels non effectués, flows de reproduction rouges ou non rejoués, bug non reproduit sur simulateur avec sa raison, correctif sans test unitaire (aucune protection durable contre une régression) avec sa raison, exigence partielle, absente ou exclue avec sa source, constat de la revue non corrigé, vérification ciblée non faite>

Traductions :
- <clé> : <statut par langue>

Fichiers de travail : git show <hash de ce commit>^:docs/tickets/<slug>/
```

- « Décisions » : les sujets tranchés et non remplacés de « Sujets analysés », une ligne chacune, sans leur numéro `Sn`. Les sujets remplacés restent dans l'historique.
- Section vide : `Rien.` (« Non fait ») ou `Aucune.` (« Décisions », « Traductions »).
- « Traductions » : module `translations`. Sans lui, la section est retirée du message.
- Les fichiers et commits du ticket se retrouvent par `git log --grep='<clé>'` : le message ne les liste pas.

## 5. Commentaire au lecteur

Le lecteur (`tracker.reader`, profil `tracker.reader_profile`) lit ce commentaire. Il veut un texte très court, pas un compte rendu. Une seule version, en gestes dans l'app, sans noms de types, de fichiers ou de modules, ni `Sn`, `D-0xx`, lot ou renvoi à la spec.

Avant de rédiger, reprends les commentaires du ticket lus à l'étape 2. Chaque correction qui y est annoncée, au fil des livraisons, a sa section, avec ses limites connues. Une correction d'un défaut absent de la version publiée n'en a pas.

Sources, sans recherche dans l'historique git :
- étapes de reproduction : flows de `maestro/`, section « Reproduction », tests `(recette)`
- « Ce qui change » d'une `Task` ou d'une `Story` : « Objectif et périmètre » et tests `(recette)`
- module `translations` : liste des traductions, « Traductions » de « Notes »
- demandes non livrées : tableau de conformité de l'étape 2.

Le commentaire commence par le paragraphe `# Statut`, de texte `En attente de livraison`. Le skill de build staging puis `version-close` remplacent ce texte au fil des livraisons (RULES § « Statuts », « Remplacer un statut »). Le contenu suit sous `# Évolutions/Corrections`.

Un ticket `Bug`, ou une `Task` ou une `Story` qui corrige un défaut visible en prod, a une section par problème corrigé. Chaque section donne la correction, puis sa recette. Plusieurs problèmes : titres numérotés. Un seul problème : même structure, sans numéro.

```
# Statut
En attente de livraison

# Évolutions/Corrections
## 1. <problème en quelques mots>
### Livré
<une phrase : ce qui change pour l'utilisateur>
### Recette
<recette au format de son cas>
### Nouvelles traductions à compléter dans POEditor
| Clé | Usage | Texte FR |
| --- | --- | --- |
| <clé> | <où le texte s'affiche> | <texte FR> |

## 2. <problème en quelques mots>
### Livré
<une phrase : ce qui change pour l'utilisateur>
### Recette
<recette au format de son cas>
```

Problème reproduit dans l'app : les étapes pour reproduire le bug. Le lecteur le reproduit sur la version en prod, puis vérifie sur TestFlight que le bug a disparu.

```
Pour reproduire, sur la version en prod :
1. <geste dans l'app>
2. <geste dans l'app>
Constat dans la <X.Y.Z+build> : <ce qui se passe>.
Correction : <ce qui se passe avec le correctif>.
```

`<X.Y.Z+build>` : la version publiée et son build, lus dans les versions publiées à l'étape 1 (RULES § « Lire l'état »), par exemple `1.4.1+162`.

Les étapes viennent du flow Maestro, de la section « Reproduction » ou du test `(recette)` du problème, reformulées en gestes dans l'app. Chaque recette donne toutes ses étapes, même si elles répètent celles d'une autre section : jamais de « refaire les étapes du point 1 », qui ne dit pas où s'arrêter.

Les étapes se font dans l'app iOS seulement, jamais sur un autre outil. Un chemin de navigation s'écrit avec `>` : « Réglages > Compte > Notifications ». Une étape qui passe par un menu réservé au staging (menu de debug) s'écrit « Pour reproduire, sur la version en staging <X.Y.Z+build> : » : la version staging porte le même numéro et le même build que la prod. Le menu doit exister dans cette version : une ligne ajoutée par le ticket n'y est pas.

Problème sur une donnée envoyée au serveur, sans effet visible dans l'app iOS : un exemple de valeur avant et après, et l'appel réseau à regarder. La donnée corrigée est dans « Livré ».

```
Pour tester : <geste dans l'app qui déclenche l'appel>, puis regarder les appels
<MÉTHODE> <endpoint>, champ <champ>.
Constat dans la <X.Y.Z+build> : <valeur réelle> est envoyée à <valeur fausse>.
Correction : elle part à <valeur juste>.
```

L'exemple vient du test `(recette)` du problème, ou des tests unitaires de « Tests ».

Problème non reproductible, ou reproduit seulement avec un patch temporaire dans le code :

```
Non reproductible dans l'app. La correction est validée par les tests unitaires.
```

Sans test unitaire (raison dans « Tests ») : « La correction est validée sur simulateur, avec l'erreur forcée dans le code. » Un constat connu par une source (rapport de crash, ticket de support) se cite avant, avec le texte de l'erreur et la cause probable : « Constat dans la <X.Y.Z+build> : <ce qui se passe> (<source>). Cause probable : <cause>. »

Ticket sans modification de l'app (cause serveur, analyse seule) :

```
# Statut
En attente de livraison

# Évolutions/Corrections
Aucune modification de l'app : <cause> (voir l'analyse ci-dessus).
```

Ticket `Task` ou `Story` sans défaut visible en prod (nouvelle fonction, évolution, migration) :

```
# Statut
En attente de livraison

# Évolutions/Corrections
## Ce qui change
<1 à 3 lignes : ce qui change dans l'app et où le voir>
```

Une demande venue du ticket (description ou commentaire), exclue, partielle ou absente au tableau de conformité de l'étape 2, a sa ligne sous `# Non livré`. Cette section suit `# Évolutions/Corrections`, quel que soit le modèle du commentaire. Elle est absente quand tout est livré.

```
# Non livré
- <demande, en gestes dans l'app> : <ce qui manque, ou la raison de l'exclusion, en une phrase>
```

La raison d'une exclusion vient de sa source (sujet tranché, commentaire du ticket).

Le commentaire ne contient ni parcours de non-régression, ni décisions, ni reste à faire hors « Non livré ». Ces points sont le travail du développeur et restent dans le message de clôture. Il ne pose aucune question : tout est décidé avant la clôture. Une question encore ouverte est un reste à faire du formulaire 1.

Liste des traductions : module `translations` (`poeditor`). C'est la seule liste des textes destinée au lecteur, une ligne par clé. Par défaut, elle porte le titre « Nouvelles traductions à compléter dans POEditor », les colonnes du modèle ci-dessus, et les clés à traduire par le lecteur. Le fichier `translations.rules` de la config peut la redéfinir dans son § « Liste pour le lecteur » : titre, colonnes et clés listées. Facultative : seulement dans la section du problème qui a au moins une clé listée (« Traductions » de « Notes »).

## 6. Audit

- [ ] Chaque sujet tranché et non remplacé est dans un commentaire de code validé ou dans « Décisions ».
- [ ] Chaque lot de « Lots » est dans le résumé ou dans « Non fait ».
- [ ] Chaque section du commentaire au lecteur vient d'une source de l'étape 5, sans recherche dans l'historique git. Chaque test `(recette)` a sa section.
- [ ] Module `translations` : « Traductions » couvre chaque clé du relevé du script (FORMAT § « Traductions »), et chaque langue non traduite est aussi dans « Non fait ».
- [ ] Les commentaires de code et le commentaire au lecteur respectent leurs règles (étapes 3 et 5).
- [ ] Le commentaire au lecteur commence par `# Statut` et `En attente de livraison`, puis `# Évolutions/Corrections` avec une section par problème corrigé (« Livré », puis « Recette » au format de son cas), ou `## Ce qui change` pour une `Task` ou une `Story` sans défaut, puis `# Non livré` s'il y a lieu, et rien d'autre.
- [ ] Module `translations` : chaque clé de la liste des traductions (étape 5, défaut ou § « Liste pour le lecteur » de `translations.rules`) est dans cette liste, dans sa section.
- [ ] Ticket `Bug` : chaque flow de reproduction est vert au rejeu de l'étape 1, sinon il est dans « Non fait », comme le rejeu non fait et le bug non reproduit. Un correctif `Sans test unitaire` est dans « Non fait », avec sa raison.
- [ ] Revue (étape 2) : chaque exigence partielle, absente ou exclue, chaque constat non corrigé et chaque vérification ciblée non faite est dans « Non fait ». Une revue sautée pour un lot sans `✓` y est aussi. Chaque demande venue du ticket et non livrée est aussi sous `# Non livré` du commentaire au lecteur.

Annonce `Audit : N corrections`.

## 7. Validation et commits

**Formulaire 3** : commentaire au lecteur. L'utilisateur le valide ou le fait retoucher, autant de fois qu'il veut. Validé, il est écrit hors du dépôt pour l'étape 8 :

```bash
reader_comment=$(mktemp -t reader-comment) && cat > "$reader_comment" <<'TXT'
<texte validé>
TXT
echo "reader_comment=$reader_comment"
```

**Formulaire 4** : message de clôture et commits, dans cet ordre :
1. les commentaires de code du formulaire 2, s'il y en a : `docs(<scope>): … #<clé>`
2. la suppression de `docs/tickets/<slug>/` (`git rm -r`, hors fichiers « ne jamais commiter » de `TICKET.md`), avec le message de clôture.

Procédure de commit : FORMAT § « Commits ».

### Termes du ticket

Module `translations`, ticket seulement : le fichier `translations.rules` de la config a un § « Termes du ticket ». Sans ce §, section sautée. Claude lit ce § dans le fichier `translations.rules`, même déjà chargé ailleurs, puis le suit après les commits du formulaire 4 et avant § « Clés retirées » : les termes du ticket sont revus selon la version du ticket, sûre seulement à la clôture (ticket déplacé, version numérotée depuis). « Traductions » de `TICKET.md` se lit dans le parent du commit de clôture, qui a supprimé le fichier : `git show <hash>^:docs/tickets/<slug>/TICKET.md`. Chaque geste est montré, puis fait après accord. Un geste refusé ou en échec ne bloque pas la clôture : il va dans le récapitulatif de l'étape 9, avec sa raison.

### Clés retirées

Module `translations`, ticket seulement : le fichier `translations.rules` de la config a un § « Clés retirées ». Sans ce §, section sautée. Claude lit ce § dans le fichier `translations.rules`, même déjà chargé ailleurs, puis le suit après les commits du formulaire 4, après § « Termes du ticket », et avant l'intégration : les termes que le code de la branche ne lit plus sont marqués ou supprimés dans le service de traduction, chaque geste montré, puis fait après accord. Un geste refusé ou en échec ne bloque pas la clôture : il va dans le récapitulatif de l'étape 9, avec sa raison.

### Étape suivante de l'Epic

Ticket seulement, après les commits du formulaire 4 et § « Clés retirées », avant § « Paquet partagé ». Le message de clôture est commité. L'étape passe avant le formulaire 5 : le mode d'intégration choisi ensuite, « Pas maintenant » compris, ne la change pas. Schéma, définitions et modèles : FORMAT § « Epic ».

1. **Parent** : adaptateur § « Lire le parent ». Aucun parent, ou parent qui n'est pas un Epic : section sautée, sans message ni phase. Epic trouvé : phase `clôture : epic`. Epic à migrer : une ligne le dit, et la section s'arrête.
2. **Lecture** :
   - la description de l'Epic
   - les titres des enfants, clos compris (adaptateur § « Lister les enfants »)
   - les enfants ouverts, sans le ticket clos, avec leur fiche et leurs reports
   - « Décisions » et « Non fait / reporté » du message de clôture.
3. **Reports** : un par enfant ouvert, démarré ou non, dont le ticket clos change le travail et qui n'a pas déjà ce report. Textes en entier dans la réponse, puis **formulaire des reports** (choix multiple). Accord : adaptateur § « Ajouter un commentaire ». Enfant devenu inutile, à fusionner, ou au titre devenu faux : signalé en une ligne, la clôture n'y touche pas.
4. **Étapes libres** : `## Étapes à venir`, corrigée d'après « Décisions » et « Non fait / reporté », donne les étapes libres. Un reste sans rapport avec `## Objectif` n'y entre pas : une ligne le signale. Aucune étape libre : une ligne nomme la prochaine et ce qu'elle attend (étape, enfant ou zone), rien n'est créé. Ni étape ni enfant ouvert : Epic à clore.
5. **Enfants suivants** : FORMAT § « Epic », point « Création d'un enfant », pour chaque étape libre. L'accord est le **formulaire des enfants suivants**, à deux questions : les enfants à créer (choix multiple), recommandés sauf écart avec `## Règles`, et leur version. Une retouche passe par « Other » : textes remontrés, puis formulaire reposé.
6. **Description de l'Epic** : les corrections du point 4, plus une cible ou une règle changée par « Décisions ». Texte actuel et texte nouveau de chaque modification dans la réponse, puis **formulaire de l'Epic** (écrire, ne pas écrire). Aucune correction : pas de formulaire. Le retrait d'une étape devenue un enfant a déjà son accord : il s'écrit dans tous les cas, « ne pas écrire » compris, et avec les corrections en une seule écriture (adaptateur § « Modifier un ticket », FORMAT § « Epic », point « Écriture simultanée »).

Refus ou échec d'un point : une ligne dans le récapitulatif de l'étape 9, avec sa raison, et la clôture continue.

### Paquet partagé

Branche de chore ou de ticket qui modifie le paquet : son arbre diffère du dernier commit de squash du subtree, comme au contrôle de `.claude/scripts/check.sh`. `git log -1 --format=%h --grep='^git-subtree-dir: .claude/vendor/my-ticket-workflow/*$' HEAD` donne ce commit `<squash>`, puis `git diff --quiet <squash> HEAD:.claude/vendor/my-ticket-workflow` échoue. Sinon, section sautée : une branche qui tire seulement une version publiée (`subtree pull`) n'a rien à publier. Le paquet est publié avant la fusion dans la cible (`develop` pour une chore, la base pour un ticket) : un autre projet ne tire qu'une version taguée, et une branche d'intégration ne porte jamais une édition du paquet non renvoyée.

`<préfixe>` : `.claude/vendor/my-ticket-workflow`. `<url>`, pour la lecture : `package.url` de la config, sinon la constante `DEFAULT_PACKAGE_URL` de `.claude/scripts/check.sh`. `<push_url>`, pour le push : `package.push_url`, sinon `package.url` si elle est définie (les deux désignent le même dépôt), sinon `DEFAULT_PACKAGE_PUSH_URL`. Une commande git par appel. Un chemin donné par une commande (`<pkg>`) est recopié en clair dans les suivantes : une variable du shell ne survit pas d'un appel à l'autre.

1. **Dernière version publiée** : `git ls-remote --tags --refs <url> 'refs/tags/v*'`. Code non nul (réseau, URL fausse) : arrêt, rien n'est écrit. Sinon, le plus haut tag selon `sort -V`, comparé à `<préfixe>/VERSION` :
   - aucun tag : première publication, `X.Y.Z` = `VERSION`
   - tag égal à `VERSION`, et commit de version de cette branche présent (`git log --oneline --grep='^docs: version <VERSION>$' origin/<cible>..HEAD -- <préfixe>` non vide) : la branche a déjà publié `X.Y.Z` = `VERSION`, puis s'est arrêtée. Reprise au point 6
   - tag égal à `VERSION`, sans ce commit : `X.Y.Z` est monté depuis ce tag, selon les règles en tête de `<préfixe>/CHANGELOG.md` (majeur : migration requise, mineur : ajout sans obligation, correctif : aucun geste)
   - `VERSION` plus haut que le tag : version écrite par une clôture interrompue, `X.Y.Z` = `VERSION`
   - tag plus haut que `VERSION` : un autre projet a publié depuis le dernier `subtree pull`. Arrêt, sans commit ni push : la branche monte d'abord vers ce tag (README du paquet § « Montée de version », migration comprise), puis la clôture reprend. Le numéro tient alors compte des deux éditions, et aucune version n'est publiée deux fois.
2. **Version** : entrée `## X.Y.Z (AAAA-MM-JJ)` du CHANGELOG, « Changements » et « Migration », écrite ou complétée d'après les commits du paquet (`git log --oneline --no-merges origin/<cible>..HEAD -- <préfixe>`, sans la fusion du `subtree pull`), et `VERSION`. Rien n'est commité à ce point.
3. **Formulaire du paquet** : version, entrée du CHANGELOG en entier, puis le commit de version et les gestes des points 4 à 6. Refus : `git restore <préfixe>/CHANGELOG.md <préfixe>/VERSION`, et la clôture s'arrête avant la fusion, rien n'est poussé. Accord : commit du paquet seul, `docs: version X.Y.Z` (FORMAT § « Commits »). Rien à commiter (relance après un arrêt) : pas de commit.
4. **Renvoi** : `git subtree push -q --prefix <préfixe> <push_url> <branche>`. Il pousse la branche `<branche>` dans le dépôt du paquet. `-q` coupe la progression, une ligne par commit du projet parcouru (environ 30 s pour 4 000 commits).
5. **Publication**, dans un clone temporaire du paquet, sur sa branche `main`. D'abord, le tag ne doit pas exister : `git ls-remote --tags <url> refs/tags/vX.Y.Z` a une sortie vide. Sortie non vide : un autre projet a publié ce numéro entre-temps. Arrêt avant le clone : la branche monte vers ce tag comme au point 1 (tag plus haut que `VERSION`), puis la clôture reprend au point 1, avec un nouveau commit de version au point 3. Ensuite :
   ```bash
   pkg=$(mktemp -d "${TMPDIR:-/tmp}/paquet.XXXXXX") && git clone -q -b main <url> "$pkg" && echo "pkg=$pkg"
   git -C <pkg> merge --no-ff origin/<branche> -m "Merge branch '<branche>'"
   git -C <pkg> tag -a vX.Y.Z -m "Version X.Y.Z"
   git -C <pkg> push --atomic <push_url> main vX.Y.Z
   git -C <pkg> push <push_url> --delete <branche>
   ```
   - Conflit (le paquet a reçu la version d'un autre projet) : `git -C <pkg> merge --abort`, arrêt, clone gardé et fichiers présentés.
   - Push refusé : `--atomic` ne publie ni `main` ni le tag. Arrêt, clone gardé, erreur présentée.

   Fin : `rm -rf <pkg>`.
6. **Retour** : `git subtree pull -q --prefix <préfixe> <url> vX.Y.Z --squash -m "Merge du paquet my-ticket-workflow vX.Y.Z"`, puis `.claude/scripts/link.sh`, qui finit par le contrôle. Il est muet, sauf un hook `commit-msg` installé avant le relais, que le `make setup` du projet (ou son équivalent) remplace après la fusion.

## 8. Intégration

Branche qui modifie le paquet (§ « Paquet partagé »), dans son worktree, avant tout `ExitWorktree` : `.claude/scripts/check.sh` ne sort ni « Paquet modifié dans le projet et pas encore renvoyé », ni « Paquet tiré de … », ni « Tag … absent ». Une de ces lignes : arrêt avant le formulaire 5, la cible ne reçoit pas un paquet non publié. Reprise par § « Paquet partagé », point 1.

Enfant d'un Epic, dans son worktree, avant tout `ExitWorktree` : `git fetch -q origin <cible>`, puis `git rev-list --count HEAD..origin/<cible>`, et `git log --oneline <commit de clôture>..HEAD -- . ':!.claude'`. Base qui a avancé (nombre non nul), ou code commité après la clôture (sortie non vide, un correctif par exemple) : le contrôle « App livrable » de l'étape 1 est refait. Échec : arrêt avant le formulaire 5. Après le commit du correctif, `/ticket-close` reprend ici, même après un `/clear` (cas « Clôture interrompue », en tête de ce skill).

Session dans le worktree du ticket : `ExitWorktree` (`keep`) d'abord. La suite se lance depuis le dépôt principal, et le worktree du ticket pourra être retiré.

Refais le fetch et le contrôle de cohérence de l'étape 1 : une release a pu être coupée ou publiée entre-temps. Working tree du ticket propre, sinon arrête-toi et signale-le.

**Formulaire 5** : mode d'intégration, le recommandé en premier (celui de `CLAUDE.local.md`, sinon la pull request) :
- **Fusion directe** dans `<cible>`, locale, sans push
- **Pull request** : push de la branche, commentaire au lecteur publié, pull request créée ou son lien
- **Pas maintenant** : arrêt, worktree, branche et simulateur dédié gardés.

### Fusion directe

Module `poc`, ticket d'une version POC : la cible est `poc/<nom>`, jamais `develop` (RULES § « POC »). `poc/<nom>` ne figure dans aucun nettoyage du formulaire 6.

1. Checkout de la cible (RULES § « Checkout d'une branche ») :
   - extraite dans un dossier : `<dir>` = ce dossier, working tree propre, sinon arrête-toi
   - extraite nulle part : worktree temporaire, `wt=$(mktemp -d -t merge-<clé>) && git worktree add -q "$wt" <cible> && echo "wt=$wt"`, et `<dir>` = ce chemin.

   La cible locale n'est pas en avance sur origin (`git -C <dir> rev-list --count origin/<cible>..<cible>` à 0), sinon arrête-toi : le push embarquerait ces commits.
2. Fusion :
   ```bash
   git -C <dir> pull -q --ff-only origin <cible>
   git -C <dir> merge --no-ff <branche> -m "Merge branch '<branche>' into <cible> #<clé>"
   git -C <dir> log -1 --format='%h %p %s'
   ```
   Le commit a deux parents et la cible ne contient plus `docs/tickets/<slug>/`. Conflit : arrête-toi et présente les fichiers. Dans un worktree temporaire, `git -C <dir> merge --abort` puis `git worktree remove "$wt"`.

**Formulaire 6** (choix multiple), chemins et tailles (`du -sh`) affichés :
- pousser `<cible>`, puis commentaire au lecteur et passage au statut `a-livrer`
- supprimer le worktree et la branche locale du ticket
- supprimer la branche distante, si `origin/<branche>` existe (avec le push seulement)
- supprimer les dossiers de build du worktree : chaque ligne de `.claude/scripts/worktree-derived-data.sh <racine du worktree>` (DerivedData MobileBuildMCP et Xcode, workspace MobileBuildMCP du worktree), avec sa taille, plus les runs finis de `test-products` des workspaces trouvés. Le script se lance avant la suppression du worktree
- libérer le simulateur dédié `<nom court>`, s'il existe : il retourne au pool, ou il est supprimé si le pool est plein (FORMAT § « Nom court, onglet herdr et simulateur »)
- supprimer le rapport de revue, avec l'URL de chaque page privée et le chemin du dossier de travail `<git-common-dir>/claude/review/<slug>/` de `ticket-review`. URL : `review_report` lu à l'étape 1, ou rendue par `ticket-review` à l'étape 2. Relance de l'étape 8 sans cette URL en contexte : `review_report` du `TICKET.md` du parent du commit de clôture (FORMAT § « Retrouver un ticket clos »). Chore sans session : les URL rendues par chaque appel de `ticket-review` de la conversation. Sans URL, la case supprime le dossier seul, s'il existe. Ni URL ni dossier : pas de case. Personne ne relit le rapport après la clôture : une réouverture lit le message de clôture et `TICKET.md` dans son parent, qui portent les constats non corrigés.

**Répartition** : une question du formulaire porte 4 cases au plus. Une case absente (branche distante, simulateur, rapport) ne compte pas. Total de 4 cases ou moins : une seule question. Au-delà : deux questions à choix multiple dans le même formulaire, « Git » (push, worktree et branche locale, branche distante) et « Nettoyage » (dossiers de build, simulateur dédié, rapport de revue). « Git » a toujours le push et le worktree, donc chaque question a au moins 2 cases.

Sans push : ni commentaire ni transition, le ticket reste `en-cours` et le récapitulatif le signale.

### Pull request

1. `git push -u origin <branche>`, puis commentaire au lecteur, sans transition.
2. Création de la pull request (adaptateur `forge-<forge.provider>` § « Pull request »), titre `<Sujet> #<clé>`.
3. Rappel : règles de fusion de l'adaptateur forge, § « Pull request ». Le ticket reste `en-cours` : le skill de build staging le passera au statut de son type quand il sera dans un build (RULES § « Statuts », point « Statut au build »).

**Formulaire 6** (choix multiple), chemins et tailles affichés : supprimer le worktree et la branche locale, supprimer les dossiers de build du worktree (même liste qu'en fusion directe), libérer le simulateur dédié s'il existe, supprimer le rapport de revue (même case qu'en fusion directe). 4 cases au plus : une seule question.

### Exécution du formulaire 6

Dans cet ordre, pour chaque choix retenu :
1. Push : `git -C <dir> push origin <cible>`. Push refusé : arrêt de tout le nettoyage. La fusion reste locale dans `<dir>` (worktree temporaire compris, chemin affiché), à pousser à la main ou par une relance de l'étape 8.
2. Commentaire au lecteur (fichier `reader_comment` de l'étape 7) puis transition, selon RULES § « Statuts » (« Écrire dans un ticket »).
3. Rapport de revue : outil Artifact, `action: delete`, `url` = chaque URL de la case. L'outil demande sa propre confirmation. Puis `rm -rf <git-common-dir>/claude/review/<slug>/`, chemin donné par `git rev-parse --path-format=absolute --git-common-dir`. Le journal `review-log.jsonl` reste. Ce point passe avant le worktree : il ne dépend ni du worktree ni des branches, et un arrêt du nettoyage au point 5 ne le saute pas. Refus ou échec : une ligne dans le récapitulatif, et le nettoyage continue.
4. Branche distante : après `git merge-base --is-ancestor origin/<branche> origin/<cible>`, `git push origin --delete <branche>`.
5. Worktree du ticket : `git worktree remove <dossier>`, sans `--force`. Refus : il reste des fichiers non suivis, présente-les et arrête le nettoyage.
6. Branche locale, si ses commits sont conservés ailleurs (`git merge-base --is-ancestor <branche> <cible>` en fusion directe, `<branche> origin/<branche>` en PR) : `git branch -D <branche>`. `-D` car `-d` compare avec la branche courante du dépôt principal et refuse une branche fusionnée dans une release. Contrôle négatif : la branche reste, et c'est signalé.
7. Dossiers de build : chaque chemin de la liste du formulaire 6, `rm -rf <chemin>`. Puis les runs finis de `test-products`, dans chaque workspace d'une ligne `mobilebuildmcp` encore sur le disque (workspace partagé du dépôt principal, `<workspace>/DerivedData/<dossier>`) : chaque marqueur `<workspace>/test-products/<run>.mobilebuildmcp-completed` donne le dossier `<workspace>/test-products/<run>`, supprimé avec son marqueur. Un run sans marqueur est en cours dans une autre session : il reste.
8. Simulateur dédié : `.claude/scripts/simulator-pool.sh release <udid>`. Le résultat (`released` ou `deleted`) va dans le récapitulatif.
9. Worktree temporaire de la fusion, s'il y en a un : `git worktree remove "$wt"`.

## 9. Fin

Récapitulatif : commits, fusion (sha), push, écritures dans le tracker, ce qui a été supprimé et ce qui reste. Enfant d'un Epic (§ « Étape suivante de l'Epic ») : reports ajoutés, enfants créés avec leur clé, ou la raison de leur absence, description de l'Epic écrite ou à corriger à la main, Epic à clore ou à migrer.

## Clôture sans correctif

Cas : l'analyse montre que l'app n'est pas en cause (cas isolé, cause sur l'appareil ou chez l'utilisateur : heure, réglage, réseau), et l'utilisateur décide de ne pas traiter le ticket. La branche n'a aucun commit hors de sa base (`git rev-list --count origin/<base>..<branche>` à 0). Ce cas se présente pendant la séance d'analyse de `ticket-start`, ou ici, sur une branche de ticket sans dossier de session. Il n'y a ni `TICKET.md`, ni commit, ni fusion, ni push.

1. **Preuve** : la cause, sa preuve (code lu, source du constat) et sa limite (source non lue, par exemple). L'utilisateur confirme qu'il ne traite pas le ticket. Efface la phase (`session-phase.sh --clear`), que la clôture vienne de `ticket-start` ou de ce skill.
2. **Commentaire au lecteur** : texte entier dans la réponse, validé par l'utilisateur. Sans noms de types ni de fichiers, comme à l'étape 5 :

   ```
   # Statut
   Rien à faire

   # Analyse
   <cause en 2 ou 3 phrases>

   # Décision
   Cas isolé, non traité dans l'app. Réponse au client : <geste à conseiller>.
   ```
3. **Tracker** (RULES § « Statuts », « Écrire dans un ticket ») : commentaire, puis statut `a-livrer`. La version du ticket reste : le lecteur peut décider de traiter le ticket. Sans commit, le skill de build staging ne retient pas le ticket, et `version-close` garde le statut « Rien à faire ».
4. **Nettoyage**, après accord : contrôle (working tree propre, aucun commit hors de la base), `ExitWorktree` (`keep`), liste des dossiers de build (`.claude/scripts/worktree-derived-data.sh <racine du worktree>`, avant la suppression du worktree), `git worktree remove <dossier>`, `git branch -D <branche>`, puis ces dossiers de build (exécution du formulaire 6, point 7) et le simulateur dédié s'il existe. Rien n'a été poussé : il n'y a pas de branche distante.

Récapitulatif : commentaire, transition, suppressions.
