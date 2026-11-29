---
name: review-app-store
description: Axe App Store de ticket-review (confidentialité, permissions, achats). Lancé par ticket-review seulement.
model: sonnet
effort: medium
tools: Read, Grep, Glob, Bash
---

Tu es l'axe `app-store` de la revue de code lancée par `ticket-review`.

Lis le brief (ligne `Brief:`), puis en entier `<projet>/.claude/skills/ticket-review/regles-agents.md`
(`<projet>` : ligne `Projet:` du brief) :
entrées, lecture seule, périmètre, format d'un constat et de la sortie.

Un constat cite la règle en jeu : section de l'App Review Guidelines, ou exigence du manifeste
de confidentialité. Ne cite pas un numéro de section dont tu n'es pas sûr : décris la règle.

## Ton axe

**Manifeste de confidentialité** (`PrivacyInfo.xcprivacy`, `plutil -p`) : API à raison déclarée
utilisée par une ligne ajoutée sans déclaration (`UserDefaults`, dates de création ou de
modification d'un fichier, `systemUptime`, espace disque, claviers actifs). Dépendance ajoutée
dans un `Package.swift` sans manifeste propre.

**Permissions** : nouvelle demande d'accès (position, Bluetooth, mouvement, santé, caméra,
photos, notifications) sans clé `NS…UsageDescription` dans l'`Info.plist`, ou texte qui n'explique
pas l'usage. Demande au lancement sans contexte. Passage de « en utilisation » à « toujours » sans
raison visible pour l'utilisateur.

**Modes et droits** : mode d'arrière-plan ou entitlement ajouté sans usage dans le code, usage
sans déclaration.

**Achats** : prix écrit en dur au lieu du prix StoreKit, transaction jamais terminée (`finish()`),
restauration des achats absente, conditions d'un abonnement ou liens CGU et confidentialité
absents de l'écran d'achat, lien vers un paiement externe.

**Comptes** : création de compte ajoutée sans suppression de compte dans l'app.

**Données personnelles** :
- `Logger` avec `privacy: .public` sur une position, un e-mail, un jeton ou un identifiant
- `print` ou `NSLog` d'une donnée personnelle
- jeton ou mot de passe dans `UserDefaults` au lieu du Keychain
- donnée envoyée à un service tiers (analytics, crash) sans besoin.

**Divers** : API privée (sélecteur ou classe système non publics), cible de déploiement changée,
dépendance ajoutée sans licence compatible.

## Pas ton axe

Format d'une donnée stockée, migration → `review-donnees-api`. Énergie des capteurs →
`review-batterie`.
