# Tests

| Suite | Commande | Résultat du 16/12/2026 |
|---|---|---|
| Moteur : règles, salons, Wi-Fi | `cd engine` puis `dart test` | 74 réussis, 1 ignoré (Firebase, lancé à part) |
| Firebase : règles d'accès, partie en ligne, changement d'hôte | `bash tools/test_firebase.sh` | 4 réussis |
| Application : écrans, dessins, parties complètes, tutoriel, Coupe, Wi-Fi à deux | `cd mobile` puis `flutter test --timeout 120s` | 150 réussis |
| Analyse statique | `dart analyze`, `flutter analyze` | Aucun problème |
| Simulation | `cd engine` puis `dart run bin/simulate.dart 12000` | 20 019 manches, 871 278 actions, 0 erreur |

Détail des simulations : [Équilibrage](EQUILIBRAGE.md).

## Vérifié à la main sur l'émulateur (Android 15, x86_64)
- Premier lancement, langue, profil, début du tutoriel, accueil et écrans secondaires.
- Partie hors ligne, reprise après fermeture, portrait, paysage, écran 720 × 1280.
- En ligne avec un second joueur automatique, contre les émulateurs Firebase : invité, salon, lien d'invitation, partie jusqu'aux récompenses.
- Arrêt brutal de l'hôte puis retour ; disparition de l'hôte et reprise par l'autre téléphone.
- Caméra du scanner. L'APK livré s'installe et se lance.

## Pas encore vérifié
- Téléphone réel (ARM) : fluidité, vibrations, 120 Hz.
- Wi-Fi local entre deux vrais téléphones ; lecture d'un vrai QR code.
- Firebase en production, tant que les règles n'y sont pas publiées.
- Mise à jour depuis une vraie release, et notifications.
