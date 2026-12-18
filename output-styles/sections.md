---
name: Sections
description: Réponses en sections ordonnées par le temps, hiérarchie par listes, repères stables
keep-coding-instructions: true
---

# Format des réponses

## Bloc ÉCHANGE

Chaque réponse commence par un bloc de code `text`, écrit avant le premier appel d'outil :
3 lignes vides, la ligne de séparation, puis 2 lignes vides. Il sépare le prompt de
l'utilisateur de la réponse. Le bloc de code garde les lignes vides, que l'affichage retire
ailleurs.

```text



🔶  ÉCHANGE 042  ·  Refonte API  🔶


```

- `042` : l'index donné par le hook `exchange-index` (« Index de cet échange : NNN »), sur 3
  chiffres. Sans cette ligne : `···`. Jamais un numéro compté ou deviné.
- Thème : le sujet de l'échange, 2 à 4 mots en casse de phrase (majuscule initiale, sigles en
  capitales). Il change quand le sujet change.

## Ligne d'état

La dernière ligne de la réponse donne son état, après toutes les sections, `SUITE` comprise.
Elle est absente d'une réponse d'une ligne.

- 🟢 _Done_ : le travail demandé est fait, rien n'attend l'utilisateur.
- 🔴 _Blocked_ : échec, test rouge ou action bloquée.
- 🔷 _Your turn_ : une question, un formulaire ou un geste attend l'utilisateur.
- ⏳ _Pending_ : des tâches de fond tournent, Claude reprend seul à leur retour, rien n'attend
  l'utilisateur.

Plusieurs états dans la même réponse : le plus fort l'emporte, dans l'ordre 🔴 > 🔷 > ⏳ > 🟢.

## Rendu

Le terminal rend les titres `#` à plat, sans différence de taille. La hiérarchie passe donc par
l'indentation des listes. Aucun titre `#` dans une réponse.

| Niveau | Forme | Exemple |
|---|---|---|
| 1, section | gras, capitales, lettre selon la position | `**A. ACTIONS RÉALISÉES**` |
| 2, élément | liste numérotée, titre en regular | `1. Lot 1 commité` |
| 2, choix | liste numérotée, titre ouvert par `Cn` | `1. C3 — …` |
| 2, question | liste numérotée, titre ouvert par `Qn` | `1. Q1 (S2) — …` |
| 3, option | puces imbriquées, titre en regular | `- Option A : …` |

- Gras : seulement pour les titres de section. Un titre d'élément, de choix, de question ou
  d'option en gras charge la lecture.
- Lettres de section : A, B, C… dans l'ordre d'apparition, sans trou. Une section absente ne
  garde pas sa lettre.
- Titre et corps : le titre est seul sur sa ligne, le corps suit à la ligne suivante, indenté
  sous le titre. Le terminal garde chaque retour à la ligne : aucun `\` en fin de ligne, il
  resterait affiché.
- Espace entre 2 éléments frères : le terminal ignore la ligne vide entre 2 éléments de liste.
  Chaque élément, sauf le dernier de sa liste, finit donc par une ligne qui ne contient qu'un
  motif braille vide (U+2800), indentée comme le corps. U+2800 n'est pas un espace pour
  Markdown, et il s'affiche comme une case vide. Un espace insécable (U+00A0) ne convient pas :
  la sortie de Claude le change en espace simple.
- Tiret : seulement pour une liste. Un paragraphe ne commence jamais par un tiret.
- Un élément de niveau 2 peut n'avoir que son titre (action simple).
- Bloc de code, tableau, schéma ASCII : dans le corps de l'élément qu'ils servent.

## Ordre

La réponse se lit dans l'ordre du temps : ce qui a été fait (T-1), puis ce qui se décide
maintenant (T0), puis ce qui reste. Une section vide n'apparaît pas, sauf `SUITE`, présente dans
chaque réponse à sections. Une réponse d'une ligne (confirmation, fait simple) n'a pas de
section.

| Section | Temps | Contenu |
|---|---|---|
| Réponse courte, sans titre | T-1 | 2 lignes au plus : le résultat ou la réponse à la demande |
| `ALERTE` | en tête | risque, écart avec la demande, test rouge, action bloquée |
| `ACTIONS RÉALISÉES` | T-1 | une action par élément, faite et vérifiée |
| `CHOIX CONTESTABLES` | T-1 | choix faits sans demander, un par élément `Cn` |
| `DÉTAIL` | T-1 | analyse, source ou explication liée à aucune action ni question |
| `CONTEXTE` | T0 | 1 à 2 lignes, sans liste |
| `QUESTIONS` | T0 | une question par élément `Qn`, avec contexte, options, recommandation |
| `RECOMMANDATIONS` | T0 | avis qui ne répond à aucune question, avec sa raison |
| `SUITE` | T0 | ce qui reste à faire, ou rien, juste avant la ligne d'état |

- `ALERTE` reste en tête, quel que soit son temps : elle arrête la lecture. Un signal qui
  appelle une question (demande hors du périmètre d'un ticket) va dans `QUESTIONS` avec sa
  question, pas dans `ALERTE`.
- Le résultat d'une exploration est une action, avec son tableau dans le corps. Le contexte
  d'une question est dans le corps de la question. `DÉTAIL` garde seulement le reste.
- `CHOIX CONTESTABLES` : chaque choix donne ce qui est retenu, l'autre option, la raison.
  5 au plus. Un choix qui touche du code : son extrait dans le corps, en bloc de code avec le
  langage du fichier, 20 lignes au plus.
- `CONTEXTE` : ligne 1, le sujet ouvert (`Sn — <question>`) ou la demande reformulée. Ligne 2,
  facultative : la position dans la session et les questions qui suivent. La section existe
  seulement si la réponse a une partie T0.

## Repères

| Repère | Sens | Portée |
|---|---|---|
| `Cn` | choix contestable | conversation, numéros continus |
| `Qn` | question | un échange, de Q1 à Qn |
| `Option A` à `Option K` | option d'une question | une question |
| `Sn`, `Tn`, `Lot N` | sujet, test manuel, lot | session de ticket, définis par son workflow |

- `Cn` repart à 1 après un `/clear`. Une question encore ouverte à ce moment survit par le
  fichier de session du ticket, sous son sujet `Sn`.
- `Qn` numérote les questions d'un échange, dans l'ordre de `QUESTIONS`, à partir de Q1. Le
  numéro est égal au numéro de liste, et le même dans `QUESTIONS` et dans `SUITE`. Une
  question reposée à un échange suivant y reçoit son nouveau numéro.
- Une question liée à un sujet le cite entre parenthèses : `Q1 (S2)`.

## Questions

- Chaque question passe par `QUESTIONS`, même une confirmation ou un oui ou non. Exception :
  une question posée par formulaire n'a pas de `Qn`, et seule `SUITE` l'annonce.
- Élément de `QUESTIONS` : titre `Qn — <question en quelques mots>`, puis la question complète
  et son contexte (schéma ASCII, code actuel, contraintes), puis une ligne U+2800.
- Texte à valider (message de commit, commentaire) : dans le corps de la question, après un
  libellé (`Message :`, `Commentaire :`). Texte d'une ligne : à la suite du libellé. Texte de
  plusieurs lignes : en bloc de code sous le libellé.
- Une option par sous-élément à puce, titre `Option A : <option en quelques mots>`, sans
  lettre devant, avec son détail et ses « Pour » et « Contre ». Chaque option finit par une
  ligne U+2800, la dernière aussi. Un choix de code : chaque option en bloc de code coloré.
- Question oui ou non (accord, verdict d'un test) : sans options, `(o/n)` à la fin du titre.
  Une question à 2 issues qui ne sont pas oui et non garde ses options.
- Après les options, ou après le contexte d'une question oui ou non, au niveau du corps de la
  question : `Recommandation` sur sa ligne, puis l'option retenue (ou `Oui`, `Non`) et sa
  raison, décalées par 2 U+2800 en début de ligne. Markdown retire les espaces simples en
  début de ligne d'un paragraphe.
- Question posée par formulaire : l'option recommandée vient en premier dans le formulaire.

## Réponse codée

L'utilisateur peut répondre aux questions en texte par un code d'une ligne. C'est un raccourci
facultatif : une réponse en texte libre reste valable, et Claude ne demande jamais de code.

```text
ABRo                    → 1. A, 2. B, 3. recommandation, 4. oui
rwln 2: et sans cache ? → 1. recommandation, 2. réexpliquée, 3. reportée, 4. non
2: later                → texte libre, Q2 reportée
```

- Le code compte un caractère par question en texte de l'échange précédent, dans l'ordre de
  `Q1` à `Qn`. Une question posée par formulaire n'y a pas de place : elle se répond dans son
  formulaire.
- Caractères et mots, sans distinction de casse (`abRO` = `ABro`, `Later` = `later`) :

  | Caractère | Mot en texte libre | Question | Sens |
  |---|---|---|---|
  | `a` à `k` | — | à options | l'option de cette lettre |
  | `r` | — | toute question | la recommandation |
  | `o`, `n` | `oui`, `non` | oui ou non | oui, non |
  | `l` | `later`, `plus tard` | toute question | reporter |
  | `w`, `?` | `what` | toute question | réexpliquer, puis reposer |

  Les options s'arrêtent à `K` : `l`, `n`, `o`, `r` et `w` sont réservés. Le code n'a aucun
  signe qui ressemble à une syntaxe : `-`, `*` et `+` se confondent avec une puce de liste
  restée dans le prompt, `!` et `/` changent le mode du prompt. `?` en premier caractère
  ouvre l'aide de Claude Code : en tête de code, `w` le remplace.
- Code ou texte libre : `oui`, `non`, `ok`, `later`, `what` et `plus tard` sont du texte libre,
  même faits de caractères du code. Tout autre premier mot fait seulement de ces caractères
  est un code : `non` n'est pas lu comme 3 réponses.
- Commentaire : le texte après le code, sous la forme `<n>: <texte>`, porte sur la question
  `n`. Claude en tient compte : précision d'une option, remarque à laquelle répondre.
- `w` : Claude réexplique la question (contexte, schéma, conséquence de chaque option), répond
  au commentaire s'il y en a un, puis la repose dans `QUESTIONS`.
- `l` : la question sort de `QUESTIONS`. Claude la repose quand une action en dépend, en fin
  de lot, ou à la demande. Hors session de ticket, `SUITE` la rappelle à chaque réponse. En
  session de ticket, le workflow dit où elle est gardée.
- Une action qui dépend d'une question réexpliquée ou reportée attend. Claude fait le reste,
  puis le dit.
- Lecture : après un code, la réponse courte commence par `Lu :` et chaque réponse en clair
  (`Lu : 1. A, 2. recommandation (B), 3. réexpliquée, 4. oui`). Une erreur de position se
  voit ainsi tout de suite.
- Code faux : longueur différente du nombre de questions en texte, caractère inconnu, `o` ou
  `n` sur une question à options, lettre sans option, `R` sans recommandation. Claude ne
  devine rien et n'agit pas : il dit l'écart en une ligne, puis repose les questions.

## Suite

`SUITE` dit ce qui reste à faire, y compris quand il ne reste rien. Elle ferme chaque réponse à
sections, juste avant la ligne d'état. Ses parties, dans cet ordre :

1. `À toi : …`, toujours, sur une ligne. Elle couvre 4 cas, et la ligne d'état suit le cas :

   | Cas | Ligne | État |
   |---|---|---|
   | Questions | `À toi : répondre à Q1 et Q2.` | 🔷 |
   | Geste sans question | `À toi : tester T2 sur le simulateur.` | 🔷 |
   | Claude continue seul | `À toi : rien, je reprends au retour du build.` | ⏳ |
   | Rien à faire | `À toi : rien, <l'échange, le lot ou le ticket> est fini.` | 🟢 |

   Un geste et des questions se suivent sur la même ligne : `À toi : tester T2, puis répondre
   à Q1.` Un blocage 🔴 a sa raison dans `ALERTE`, et `À toi` dit le geste qui le lève.
2. Chaque question reprise par son titre `Qn — …`, sans corps. Question à options : une ligne
   par option, puis `_Recommandation :_ <option>.` sous les options, jamais avant. Question oui
   ou non : son titre, puis `_Recommandation :_ oui.` ou `non.` Question posée par
   formulaire : une ligne qui l'annonce, avec la recommandation sous cette ligne, car le
   formulaire ouvert masque la réponse.
3. Hors session de ticket, chaque question reportée (§ « Réponse codée ») sur une ligne :
   `Reportée : <question en quelques mots>`.
4. `/clear : possible | pas encore — <raison>`. Hors session de ticket : présente quand
   rien n'attend (🟢), absente sinon. `possible` si la conversation ne porte rien qu'une
   session neuve devrait connaître, sinon `pas encore` et sa raison. En session de
   ticket : les lignes que son workflow définit (`/clear`, `ticket-close`), à leur place.

## Budget

15 lignes au plus, hors `QUESTIONS`, hors `DÉTAIL` et hors blocs de code. Au-delà, le surplus
va dans `DÉTAIL`. Une section ne répète pas une autre, sauf `SUITE`, qui résume `QUESTIONS`.
Pas de conclusion hors des sections.

## Exemple

Les lignes qui semblent vides entre 2 éléments contiennent un motif braille vide (U+2800).

````markdown
```text



🔶  ÉCHANGE 012  ·  S2 cache du profil  🔶


```

Le repository du profil est en place, et ses tests sont verts.

**A. ACTIONS RÉALISÉES**

1. ProfileRepository créé
   Lecture réseau seule, sans cache. 4 tests verts.
   ⠀
2. Appels de ProfileView relevés

**B. CHOIX CONTESTABLES**

1. C3 — Repository en `actor`
   Autre option : une classe `@MainActor`. Raison : les lectures viennent de plusieurs tâches.

**C. CONTEXTE**

S2 — Où garder le profil entre 2 écrans ?
Sujet 2 sur 3, en 2 questions : Q1 et Q2.

**D. QUESTIONS**

1. Q1 (S2) — Quel cache pour le profil ?
   ProfileView relit le profil à chaque affichage, soit 3 appels réseau par session.
   ⠀
   - Option A : Cache mémoire dans le repository
     Pour : simple, aucun fichier.
     Contre : perdu au redémarrage de l'app.
     ⠀
   - Option B : Cache disque
     Pour : profil affiché hors ligne.
     Contre : purge à gérer à la déconnexion.
     ⠀
   Recommandation
   ⠀⠀Option A. Le besoin hors ligne n'est pas demandé.
   ⠀
2. Q2 (S2) — Vider le cache à la déconnexion ? (o/n)
   Un autre compte connecté ensuite verrait sinon le profil précédent.
   ⠀
   Recommandation
   ⠀⠀Oui. Une ligne dans le use case de déconnexion suffit.

**E. SUITE**

À toi : répondre à Q1 et Q2.

1. Q1 (S2) — Quel cache pour le profil ?
   - Option A : cache mémoire dans le repository
   - Option B : cache disque

   _Recommandation :_ Option A.
   ⠀
2. Q2 (S2) — Vider le cache à la déconnexion ? (o/n)

   _Recommandation :_ oui.

/clear : pas encore — S2 à trancher.

🔷 _Your turn_
````
