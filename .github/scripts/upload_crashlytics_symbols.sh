#!/usr/bin/env bash
# Uploads the Dart symbols of an obfuscated build (--split-debug-info) to
# Firebase Crashlytics, so Dart stack traces there show real names.
#
# Usage: upload_crashlytics_symbols.sh <symbols-dir>
# Env:   SERVICE_ACCOUNT_JSON  service account with "Firebase Crashlytics Admin"
#        FIREBASE_APP_ID       Firebase Android app ID
set -euo pipefail

symbols_dir="${1:?symbols directory required}"
app_id="$(printf '%s' "${FIREBASE_APP_ID:-}" | tr -d '[:space:]')"

if [ -z "${SERVICE_ACCOUNT_JSON:-}" ]; then
  echo "::error::Missing secret FIREBASE_SERVICE_ACCOUNT_JSON"
  exit 1
fi
if [ -z "$app_id" ]; then
  echo "::error::Missing FIREBASE_APP_ID"
  exit 1
fi
if [ -z "$(ls -A "$symbols_dir" 2>/dev/null)" ]; then
  echo "::error::No symbols in $symbols_dir"
  exit 1
fi

credentials="${RUNNER_TEMP:-/tmp}/crashlytics-sa.json"
trap 'rm -f "$credentials"' EXIT
printf '%s' "$SERVICE_ACCOUNT_JSON" > "$credentials"
export GOOGLE_APPLICATION_CREDENTIALS="$credentials"

npx -y firebase-tools@15.34.1 crashlytics:symbols:upload \
  --app "$app_id" "$symbols_dir"
