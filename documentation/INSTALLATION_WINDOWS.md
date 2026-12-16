# Préparer le PC Windows

| Outil | Version utilisée | Emplacement |
|---|---|---|
| Flutter | 3.50.3 (Dart 3.14.3) | `%USERPROFILE%\dev-tools\flutter` |
| JDK | 17 | `%USERPROFILE%\dev-tools\jdk17` |
| SDK Android | build-tools 36, NDK r28c, CMake 3.22.1 | `%USERPROFILE%\dev-tools\android-sdk` |
| Python | 3.12 | |
| Node.js | 22 ou plus (application Windows) | |
| ffmpeg | sons de la version navigateur | dans le `PATH` |
| firebase-tools | 13.35.1 (tests seulement) | `%USERPROFILE%\dev-tools\firebase` |

Autre dossier d'outils : variable `DEV_TOOLS`.

```powershell
cd mobile
```
```powershell
flutter pub get
```
```powershell
flutter run
```

Version navigateur, dans `docs/` :
```powershell
python scripts/build_web.py
```

Application Windows, à partir de `docs/` :
```powershell
python scripts/build_desktop.py
```

APK et AAB signés, dans `releases/` :
```powershell
python scripts/build.py
```

La compilation signée demande `signing/cardchaos.jks` et `signing/key.properties`. Ces deux fichiers ne sont pas dans le dépôt. **Ne jamais en créer de nouveaux** : les téléphones refuseraient les mises à jour.
