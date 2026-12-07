#!/usr/bin/env bash
# One-time: creates the permanent release keystore and stores it as GitHub repo secrets,
# so every tagged release is signed with the same key and installs as an update (data kept).
#
#   bash tools/release/setup_signing.sh
#
# Keystore + credentials go to ~/.healthtracker/ (outside the repo). BACK THAT FOLDER UP:
# without it, a future version can't be installed over the old one.
set -euo pipefail

DIR="$HOME/.healthtracker"
JKS="$DIR/release.jks"
ALIAS="healthtracker"
KEYTOOL="${KEYTOOL:-keytool}"
command -v "$KEYTOOL" >/dev/null || KEYTOOL="$JAVA_HOME/bin/keytool"

mkdir -p "$DIR"
if [[ -e "$JKS" ]]; then
  echo "$JKS already exists, not overwriting it." >&2
  exit 1
fi

PW="$(openssl rand -base64 48 | tr -dc 'A-Za-z0-9' | head -c 32)"
"$KEYTOOL" -genkeypair -keystore "$JKS" -storetype PKCS12 -keyalg RSA -keysize 4096 -validity 10000 \
  -alias "$ALIAS" -storepass "$PW" -keypass "$PW" -dname "CN=HealthTracker" >/dev/null
printf 'keystore: %s\nalias: %s\nstorePassword: %s\nkeyPassword: %s\n' "$JKS" "$ALIAS" "$PW" "$PW" \
  > "$DIR/release-credentials.txt"

base64 -w0 "$JKS" | gh secret set ANDROID_KEYSTORE_BASE64
printf '%s' "$PW" | gh secret set ANDROID_KEYSTORE_PASSWORD
printf '%s' "$PW" | gh secret set ANDROID_KEY_PASSWORD
printf '%s' "$ALIAS" | gh secret set ANDROID_KEY_ALIAS

echo "Done. Keystore and password are in $DIR. Back up that folder."
gh secret list
