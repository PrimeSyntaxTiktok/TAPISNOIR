# Sécurité

## Ce qui est protégé
- L'arbitre vérifie chaque action ; une carte inventée, un tour volé ou un message mal formé est refusé.
- Les mains adverses ne sont jamais envoyées aux autres joueurs ni aux bots.
- Les règles Firebase limitent chaque joueur à ses données, leur taille et leur forme, et refusent tout champ inconnu.
- Mots de passe gérés par Firebase Authentication : le jeu ne les enregistre jamais.
- Mises à jour en HTTPS, avec contrôle SHA-256 et même signature, puis confirmation par Android.
- Aucun secret dans le dépôt. La clé de signature reste hors de Git.
- Compte supprimable et données exportables depuis le jeu.

## Limites connues
- **L'hôte d'une partie en ligne arbitre sur son téléphone.** Une application modifiée pourrait tricher en tant qu'hôte. L'éviter demanderait un serveur dédié.
- **Pièces, niveau et classement** sont calculés par le téléphone. Les règles en bornent la progression, sans pouvoir la prouver. Rien ne s'achète avec de l'argent réel.
- Le Wi-Fi local n'est pas chiffré : à réserver aux réseaux de confiance.

## Clé de signature
`signing/` doit être **sauvegardé ailleurs que sur ce PC**. Sans lui, plus aucune mise à jour ne pourra s'installer par-dessus. `scripts/build.py` compare chaque APK à l'empreinte de `scripts/certificat.sha256`.
