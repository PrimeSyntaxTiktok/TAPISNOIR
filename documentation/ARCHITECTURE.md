# Architecture

```
engine/      Règles, bots, salons, Wi-Fi, Firebase : Dart pur, sans affichage
mobile/      Application Flutter (Android et navigateur)
desktop/     Application Windows : fenêtre Electron autour de la version navigateur
docs/        Version navigateur compilée, servie par GitHub Pages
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

## Les jeux
`RulesConfig.game` choisit le jeu (`Game` dans `engine/lib/src/config.dart`) : `quinze` (+15), `president`, `huit` (8 américain), `menteur`, `bataille`, `chevaux`, `belote`, `dame` (Dame de pique), `rami`, `puissance4` (« 4 en ligne »), `dames`, `reversi`, `morpion`, `navale` (Bataille navale) et `yams`. `chaos` reste dans l'énumération pour lire les anciennes données, mais n'est plus proposé (`boxGames` et `playModes` listent les jeux jouables). +15 et 8 américain passent par `GameEngine` et `rules.dart` ; Président, Menteur, Bataille, Petits chevaux, Belote et Dame de pique (`plis.dart`), Rami, 4 en ligne et les jeux de plateau (`duels.dart`, logique pure dans `engine/lib/src/boards.dart`) ont leur moteur dans `engine/lib/src/games/`, derrière la même interface d'arbitre. Les plateaux sont dans `GameState.horses` ; en Bataille navale, `viewFor` masque la flotte adverse (`navaleMask`). À l'écran, `mobile/lib/game/boards.dart` dessine Dames, Reversi, Morpion, Bataille navale et Yams. Les règles maison permises par jeu sont dans `houseRules`. À l'écran, `quinzeFaces` (`mobile/lib/ui/cards.dart`) choisit les faces : jeu de 52 cartes, ou numéros du Chaos.

## Notifications appli fermée
Le jeu ne pousse rien lui-même : il demande au serveur `notify/worker.js` (Cloudflare) d'envoyer, avec son jeton Firebase. Le serveur vérifie dans la base que l'envoi est légitime (hôte du salon pour un tour ou une partie publique, invitation ou demande d'ami déjà écrite par les règles), limite la fréquence (`pushlog/`), puis envoie par Firebase Cloud Messaging aux appareils de `push/<uid>`. Android et navigateur reçoivent une vraie notification ; Windows lit `inbox/<uid>` en restant dans la zone de notification. Tour de jeu : l'hôte prévient le joueur dont le membre est `away` (appli en arrière-plan) ou déconnecté, une fois par tour.

## Téléphone ou PC
`Native.pc` décide de l'affichage. Dans le navigateur, `mobile/web/chaos.js` reconnaît un téléphone ou une tablette, même en « version pour ordinateur » ; tout le reste est un PC. Sur PC, `PcShell` (`mobile/lib/ui/shell.dart`) ajoute le menu de côté ; la table (`TableGeo`) s'agrandit avec la fenêtre.

## Trois transports, un même salon
| Transport | Arbitre | Classe |
|---|---|---|
| Hors ligne | Ce téléphone | `LocalLink` |
| Wi-Fi (Android) | Téléphone de l'hôte, WebSocket + annonce UDP | `LanServer`, `LanLink` |
| En ligne | Appareil de l'hôte, relais Firebase (REST et flux SSE, WebSocket dans le navigateur) | `OnlineLink` |

L'arbitre tourne dans un isolat séparé (un Web Worker, `host.js`, dans le navigateur) : les bots Expert ne ralentissent pas l'affichage.

## Coupures en ligne
- Chaque appareil envoie un battement toutes les 7 s. Après 18 s de silence, le joueur est signalé absent, puis un bot joue pour lui ; il reprend la main à son retour.
- L'hôte sauvegarde la partie à chaque changement. S'il disparaît environ 20 s, un autre joueur reprend l'arbitrage depuis cette sauvegarde. Les règles Firebase empêchent de prendre la place d'un hôte présent.
- Un hôte qui rouvre le jeu retrouve sa partie.

## Dessins et sons
Cartes, logo Tapis Noir, avatars, icônes et effets sont dessinés par le code (`mobile/lib/ui/art.dart` : `paintLogo`, `paintMark`, `paintSpade`), donc nets à toute taille. Les icônes Android, navigateur (`mobile/web/icone*.png`) et Windows (`desktop/build/icon.ico`) sont exportées par `flutter test tool/icons_test.dart`, les sons par `tools/make_sounds.py`.

## Choix assumés
- **Pas de serveur dédié** : gratuit et sans entretien. En échange, l'hôte d'un salon en ligne est techniquement en mesure de tricher (voir [Sécurité](SECURITE.md)).
- **Pas de chat vocal** : il demanderait un relais audio payant. Il n'apparaît nulle part dans le jeu.
- **Firebase par REST** : pas de greffon natif, et le même code est testé sur PC et sur Android.
