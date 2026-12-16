# Configuration

| Réglage | Où |
|---|---|
| Nom, slogan, dépôt GitHub, lien d'invitation | `Brand` dans `mobile/lib/core/app.dart` |
| Couleurs | `C` dans `mobile/lib/ui/widgets.dart` et `art.dart` |
| Version | `mobile/pubspec.yaml`, modifiée par `scripts/release.py` |
| Projet Firebase | `_prod` dans `mobile/lib/core/cloud.dart` |
| Modes, cartes, délais, bots | `engine/lib/src/config.dart` |
| Niveaux, défis, succès, style, prix | `engine/lib/src/meta.dart` |
| Ports Wi-Fi | `lanPort` (47820 TCP) et `lanDiscoveryPort` (47821 UDP) dans `engine/lib/src/lan.dart` |

Options de compilation :

| `--dart-define` | Effet |
|---|---|
| `FB_KEY`, `FB_URL` | Utiliser un autre projet Firebase |
| `FB_EMULATOR=10.0.2.2` | Émulateurs Firebase locaux depuis l'émulateur Android |

La clé web Firebase identifie le projet et ne donne aucun droit : tout accès passe par les règles.
