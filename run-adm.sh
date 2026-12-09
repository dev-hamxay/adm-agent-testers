#!/usr/bin/env bash
# Start an ADM test run. Usage: bash run-adm.sh [android personas, default anna,layla] [brief, default briefs/adm.md]
# The APK comes from the "adm-apk" release, AES-encrypted; the workflow decrypts it with the BUILD_ARGS secret.
# New APK: bash update-adm-apk.sh <path to ADM x86_64 apk>
set -euo pipefail
PERSONAS=${1:-anna,layla}
BRIEF=${2:-briefs/adm.md}
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
URL="https://github.com/$REPO/releases/download/adm-apk/adm-x86_64.apk.enc"
gh workflow run agent-testers.yml \
  -f android_personas="$PERSONAS" -f ios_personas=none \
  -f app_dir=. -f app_id=com.aynitesoft.adm -f framework=native \
  -f android_build="curl -fsSL -o /tmp/adm.enc $URL && openssl enc -d -aes-256-cbc -pbkdf2 -in /tmp/adm.enc -out adm.apk -pass env:BUILD_ARGS_SECRET" \
  -f apk_path=adm.apk -f brief="$BRIEF"
sleep 5
gh run list --workflow agent-testers.yml --limit 1
