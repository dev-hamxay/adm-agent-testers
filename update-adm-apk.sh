#!/usr/bin/env bash
# Replace the test APK: encrypts it with the key in ~/.mobile-agent-testers/adm-apk-passphrase.txt
# (the same value as the BUILD_ARGS secret) and uploads it to the "adm-apk" release.
# Usage: bash update-adm-apk.sh "F:/tmp/Youtube downloader/dist/ADM-<version>-android-x86_64.apk"
set -euo pipefail
APK=${1:?path of the ADM x86_64 APK}
K=$(tr -d '\r\n' < "$HOME/.mobile-agent-testers/adm-apk-passphrase.txt"); export K
OUT=$(mktemp -d)/adm-x86_64.apk.enc
openssl enc -aes-256-cbc -pbkdf2 -salt -in "$APK" -out "$OUT" -pass env:K
gh release upload adm-apk "$OUT" --clobber
echo "Uploaded $(basename "$APK") as adm-x86_64.apk.enc"
