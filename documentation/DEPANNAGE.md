# Dépannage

| Problème | Solution |
|---|---|
| « Refusé par le serveur » ou impossible de choisir un pseudo | Le jeu en ligne est momentanément indisponible, réessaie plus tard |
| « Jouer en invité » échoue | Activer la connexion **Anonyme** dans Firebase Authentication |
| « Versions différentes » | Mettre le jeu à jour sur tous les téléphones |
| Partie Wi-Fi invisible | Même réseau pour tous, pas de réseau « invité » ; sinon taper l'adresse affichée chez l'hôte |
| « Application non installée » | Une version d'une autre signature est présente : la désinstaller |
| L'animation saccade | Réglages → Image → Qualité : Bas |
| Compilation : `signing/key.properties est absent` | Restaurer la sauvegarde de `signing/`, ne pas créer de clé |
| L'émulateur Android se ferme en pleine partie | Le lancer avec `-gpu host` |
| `Could not prepare isolate` sur l'émulateur | Données abîmées par un arrêt brutal : effacer les données de l'application |
