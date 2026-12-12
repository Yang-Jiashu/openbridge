#!/usr/bin/env bash
# Sign with Android SDK Build Tools. Never pass passwords as CLI arguments.
set -euo pipefail
umask 077

if [[ $# != 2 || ! -f $1 || -e $2 ]]; then
    echo "Usage: bash sign-release.sh INPUT.apk NEW_OUTPUT.apk" >&2
    exit 2
fi
: "${ANDROID_KEY_ALIAS:?Missing Android signing alias}"
: "${ANDROID_STORE_PASSWORD:?Missing keystore password}"
: "${ANDROID_KEY_PASSWORD:?Missing key password}"

tools=${ANDROID_BUILD_TOOLS:-}
if [[ -z $tools ]]; then
    tools=$(find "${ANDROID_HOME:?Set ANDROID_HOME or ANDROID_BUILD_TOOLS}/build-tools" \
        -mindepth 1 -maxdepth 1 -type d -name '[0-9]*' ! -name '*-*' | sort -V | tail -n 1)
fi
if [[ -z $tools || ! -x $tools/apksigner || ! -x $tools/zipalign ]]; then
    echo "Install Android SDK Build Tools and set ANDROID_BUILD_TOOLS to their directory." >&2
    exit 2
fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
if [[ -n ${ANDROID_KEYSTORE_BASE64:-} ]]; then
    keystore="$work/release.keystore"
    printf '%s' "$ANDROID_KEYSTORE_BASE64" | base64 --decode > "$keystore"
    unset ANDROID_KEYSTORE_BASE64
else
    keystore=${ANDROID_KEYSTORE_PATH:?Set ANDROID_KEYSTORE_PATH locally or configure ANDROID_KEYSTORE_BASE64 in CI}
fi

"$tools/zipalign" -f -p 4 "$1" "$work/aligned.apk"
"$tools/apksigner" sign --ks "$keystore" --ks-key-alias "$ANDROID_KEY_ALIAS" \
    --ks-pass env:ANDROID_STORE_PASSWORD --key-pass env:ANDROID_KEY_PASSWORD \
    --out "$work/signed.apk" "$work/aligned.apk"
unset ANDROID_STORE_PASSWORD ANDROID_KEY_PASSWORD
"$tools/zipalign" -c -p 4 "$work/signed.apk"
"$tools/apksigner" verify --verbose --print-certs "$work/signed.apk"
mv -- "$work/signed.apk" "$2"
