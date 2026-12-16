# Mises à jour

**Navigateur** : toujours à jour, la page charge la dernière version.

**Windows** : l'application lit `latest.yml` dans la dernière release, télécharge en arrière-plan et s'installe à la fermeture, ou tout de suite depuis Réglages → Version.

## Android

Le jeu regarde la dernière release GitHub. S'il y en a une plus récente :
1. il montre les nouveautés ;
2. il télécharge l'APK du téléphone en HTTPS (`CARD_CHAOS-<processeur>.apk`, sinon la version universelle) ;
3. il vérifie l'empreinte avec `SHA256SUMS.txt`, puis que la signature est la même ;
4. Android demande de confirmer l'installation.

Rien ne s'installe en silence. La progression et la partie en cours sont gardées. Si le téléchargement échoue, un bouton ouvre la page de téléchargement.

Tous les APK d'une version ont le même numéro interne : on peut passer de l'un à l'autre. On ne peut pas revenir à une version plus ancienne sans désinstaller ; pour annuler une version, publier une nouvelle version corrigée.
