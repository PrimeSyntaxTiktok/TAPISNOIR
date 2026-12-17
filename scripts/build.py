# -*- coding: utf-8 -*-
"""Compile Tapis Noir pour Android et range tout dans releases/.

Usage : python scripts/build.py [--rapide]
  --rapide : APK universel uniquement.

Produit CARD_CHAOS-release.apk (universel), CARD_CHAOS-<abi>.apk, CARD_CHAOS-release.aab,
CARD_CHAOS-debug.apk et SHA256SUMS.txt (installeur Windows compris s'il est là), puis contrôle la signature de chaque APK."""
import hashlib
import os
import pathlib
import shutil
import subprocess
import sys
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP, OUT = ROOT / "mobile", ROOT / "releases"
TOOLS = pathlib.Path(os.environ.get("DEV_TOOLS", pathlib.Path.home() / "dev-tools"))
FLUTTER = TOOLS / "flutter/bin/flutter.bat"
SDK = pathlib.Path(os.environ.get("ANDROID_HOME", TOOLS / "android-sdk"))
ENV = {**os.environ, "JAVA_HOME": str(TOOLS / "jdk17"), "ANDROID_HOME": str(SDK)}
# Empreinte du certificat : si elle change, les téléphones refusent la mise à jour.
CERT_FILE = ROOT / "scripts/certificat.sha256"
ARM = "android-arm,android-arm64"
# Les modules natifs embarquent x86_64 : sans le moteur Flutter correspondant, le jeu planterait
# au lancement sur Chromebook et émulateur.
ALL = ARM + ",android-x64"


def run(*cmd, cwd=APP, quiet=False):
    print(">", " ".join(str(c) for c in cmd))
    r = subprocess.run([str(c) for c in cmd], cwd=cwd, env=ENV, capture_output=quiet, text=True, encoding="utf-8", errors="replace")
    if r.returncode:
        sys.exit((r.stdout or "") + (r.stderr or "") + f"\nÉchec ({r.returncode})")
    return r.stdout or ""


def build(*args):
    run(FLUTTER, "build", *args)


def certificate(apk):
    signer = sorted((SDK / "build-tools").iterdir())[-1] / "lib/apksigner.jar"
    out = run(pathlib.Path(ENV["JAVA_HOME"]) / "bin/java.exe", "-jar", signer, "verify", "--print-certs", apk, quiet=True)
    return next(l.split(":")[-1].strip() for l in out.splitlines() if "SHA-256 digest" in l and "certificate" in l)


def main():
    fast = "--rapide" in sys.argv
    if not (ROOT / "signing/key.properties").exists():
        sys.exit("signing/key.properties est absent : restaure la sauvegarde de la clé, n'en crée pas une nouvelle.")
    OUT.mkdir(exist_ok=True)
    for f in [*OUT.glob("*.apk"), *OUT.glob("*.aab")]:
        f.unlink()
    apk = APP / "build/app/outputs/flutter-apk"
    build("apk", "--release", "--target-platform", ALL)
    shutil.copy(apk / "app-release.apk", OUT / "CARD_CHAOS-release.apk")
    if not fast:
        # Même numéro de version pour tous les APK, pour passer de l'un à l'autre librement.
        build("apk", "--release", "--split-per-abi", "--target-platform", ARM, "-P", "force-version-code-ignoring-abi=true")
        for abi in ("arm64-v8a", "armeabi-v7a"):
            shutil.copy(apk / f"app-{abi}-release.apk", OUT / f"CARD_CHAOS-{abi}.apk")
        build("appbundle", "--release", "--target-platform", ALL)
        shutil.copy(APP / "build/app/outputs/bundle/release/app-release.aab", OUT / "CARD_CHAOS-release.aab")
        build("apk", "--debug")
        shutil.copy(apk / "app-debug.apk", OUT / "CARD_CHAOS-debug.apk")

    for f in OUT.glob("*.apk"):
        libs = [n.split("/")[1:] for n in zipfile.ZipFile(f).namelist() if n.startswith("lib/")]
        for abi in {a for a, _ in libs}:
            if [abi, "libflutter.so"] not in libs or ("debug" not in f.name and [abi, "libapp.so"] not in libs):
                sys.exit(f"{f.name} : architecture {abi} incomplète")

    expected = CERT_FILE.read_text().strip() if CERT_FILE.exists() else None
    for f in sorted(OUT.glob("*.apk")):
        if "debug" in f.name:
            continue
        c = certificate(f)
        if expected is None:
            CERT_FILE.write_text(c + "\n", newline="\n")
            expected = c
        if c != expected:
            sys.exit(f"{f.name} : mauvais certificat ({c})")
    files = sorted([*OUT.glob("*.apk"), *OUT.glob("*.aab"), *OUT.glob("*.exe")])
    sums = [f"{hashlib.sha256(f.read_bytes()).hexdigest()}  {f.name}" for f in files]
    (OUT / "SHA256SUMS.txt").write_text("\n".join(sums) + "\n", encoding="utf-8", newline="\n")
    shutil.copy(ROOT / "CHANGELOG.md", OUT / "CHANGELOG.md") if (ROOT / "CHANGELOG.md").exists() else None
    for f in files:
        print(f"{f.name:32} {f.stat().st_size / 1e6:6.1f} Mo")


if __name__ == "__main__":
    main()
