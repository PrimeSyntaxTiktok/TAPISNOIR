# Architecture

```
engine/      Règles, bots, salons, Wi-Fi, Firebase : Dart pur, sans affichage
mobile/      Application Flutter (Android)
tools/       Sons
scripts/     Compilation et publication
signing/     Clé de signature, hors dépôt
```

## Une seule règle : l'arbitre décide
```
Joueur ── intention ──► RoomHost (arbitre) ── GameEngine ──► vue filtrée ──► chaque joueur
```
- `GameEngine` est la seule classe qui modifie une partie. Même graine et mêmes actions donnent le même résultat.
- Chaque joueur, bot compris, ne reçoit qu'une `GameView` : sa main, et le **nombre** de cartes des autres.
- L'écran ne décide d'aucune règle ; il affiche la vue et envoie des intentions.

## Trois transports, un même salon
| Transport | Arbitre | Classe |
|---|---|---|
| Hors ligne | Ce téléphone | `LocalLink` |
| Wi-Fi | Téléphone de l'hôte, WebSocket + annonce UDP | `LanServer`, `LanLink` |
| En ligne | Téléphone de l'hôte, relais Firebase (REST et flux SSE) | `OnlineLink` |

L'arbitre tourne dans un isolat séparé : les bots Expert ne ralentissent pas l'affichage.

## Coupures en ligne
- Chaque appareil envoie un battement toutes les 7 s. Après 18 s de silence, le joueur est signalé absent, puis un bot joue pour lui ; il reprend la main à son retour.
- L'hôte sauvegarde la partie à chaque changement. S'il disparaît environ 20 s, un autre joueur reprend l'arbitrage depuis cette sauvegarde. Les règles Firebase empêchent de prendre la place d'un hôte présent.
- Un hôte qui rouvre le jeu retrouve sa partie.

## Dessins et sons
Cartes, logo, avatars, icônes et effets sont dessinés par le code (`mobile/lib/ui/art.dart`), donc nets à toute taille. Les icônes Android sont exportées par `flutter test tool/icons_test.dart`, les sons par `tools/make_sounds.py`.

## Choix assumés
- **Pas de serveur dédié** : gratuit et sans entretien. En échange, l'hôte d'un salon en ligne est techniquement en mesure de tricher (voir [Sécurité](SECURITE.md)).
- **Pas de chat vocal** : il demanderait un relais audio payant. Il n'apparaît nulle part dans le jeu.
- **Firebase par REST** : pas de greffon natif, et le même code est testé sur PC et sur Android.
