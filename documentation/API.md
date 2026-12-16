# Données Firebase

Tout est sous `cardchaos/`. Les règles refusent toute donnée non prévue.

| Chemin | Contenu | Lecture | Écriture |
|---|---|---|---|
| `names/{pseudo}` | Réservation du pseudo | Connectés | Son propriétaire |
| `users/{uid}` | Profil public : pseudo, avatar, niveau, classement | Connectés | Soi |
| `private/{uid}` | Sauvegarde de la progression | Soi | Soi |
| `presence/{uid}` | En ligne, en partie ou absent | Connectés | Soi |
| `friends`, `requests`, `blocks` | Amis, demandes, blocages | Soi | Les deux joueurs concernés |
| `invites/{uid}/{de}` | Invitation à un salon | Destinataire | Amis non bloqués |
| `dm/{paire}`, `unread` | Messages privés | Les deux amis | Les deux amis |
| `boards/{tableau}/{uid}` | Classements général, classé, semaine, mois, saison | Connectés | Soi, dans des limites |
| `lobbies/{code}` | Salons publics | Connectés | Hôte |
| `rooms/{code}/live` | Hôte actuel et son dernier signe de vie | Connectés | Hôte, ou remplaçant si l'hôte a disparu |
| `rooms/{code}/in/{uid}` | Intentions vers l'arbitre | Hôte | Le joueur |
| `rooms/{code}/out/{uid}` | Vue du joueur | Le joueur | Hôte |
| `rooms/{code}/beat/{uid}` | Battement | Hôte | Le joueur |
| `rooms/{code}/snap` | Sauvegarde pour changement d'hôte | Hôte | Hôte |
| `reports`, `errors`, `games` | Signalements, erreurs, statistiques anonymes | Réservée | Connectés, une seule fois |

API externes : Firebase Identity Toolkit (connexion), Realtime Database REST, et GitHub `releases/latest` pour les mises à jour.
