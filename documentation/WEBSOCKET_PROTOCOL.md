# Protocole des salons

Les mêmes messages circulent en Wi-Fi (WebSocket) et en ligne (Firebase). Version : `protocolVersion` dans `engine/lib/src/room.dart` ; deux versions différentes ne jouent pas ensemble (`version`).

## Wi-Fi
- `ws://HÔTE:47820/room?id=…&key=…` ; ping toutes les 4 s ; 8 échecs de suite ferment la connexion.
- Annonce UDP sur le port 47821 toutes les 1,5 s : `CARDCHAOS1` suivi d'un JSON.
- Arbitre → joueur : `[canal, données]`.

## Joueur → arbitre
Chaque message porte `t` (type) et `id` (unique ; un doublon est ignoré).

| `t` | Contenu | Qui |
|---|---|---|
| `hello` | Version et profil ; sert aussi à revenir | Tous |
| `act` | `a` : intention de jeu | Joueur |
| `sync` | Redemander tout l'état | Tous |
| `chat`, `quick`, `emote` | `m`, `k`, `e` | Tous, débit limité |
| `ready`, `leave` | | Tous |
| `cfg`, `bot`, `kick`, `host`, `start`, `lobby` | Réglages, bot, exclusion, transfert, lancement, retour au salon | Hôte |

Intentions `a` : `{'a':'play',…}`, `draw`, `pass`, `call`, dénonciation, réaction au bouclier, don de carte. Elles portent la version de la vue : une intention périmée est refusée (`stale`).

## Arbitre → joueur
| Canal | Contenu |
|---|---|
| `lobby` | Code, hôte, réglages, membres |
| `game` | `v` vue filtrée, `e` événements numérotés à animer, `over` résultat final |
| `chat`, `emote` | Dernières lignes |
| `err` | `id` du message et code d'erreur |
| `bye` | Exclusion ou fermeture |

`at` augmente à chaque envoi : un message plus ancien que le dernier reçu est ignoré.
