#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 the Bogner Chess authors
# Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.
#
# Downloads the Vosk models the app bundles for spoken moves into ios/Vosk/VoskModels/<lang>, checked
# against pinned SHA-256 sums. Both are Apache-2.0 (Alpha Cephei; see NOTICE). Not in git (too
# large); run once per checkout before an iOS build.
set -euo pipefail
APP=$(cd "$(dirname "$0")/../.." && pwd)
OUT=$APP/ios/Vosk/VoskModels
CACHE=${VOSK_CACHE:-$APP/build/vosk/models}
mkdir -p "$OUT" "$CACHE"

fetch() {
  local lang=$1 name=$2 sha=$3
  local zip=$CACHE/$name.zip
  if [ ! -f "$zip" ] || ! echo "$sha  $zip" | shasum -a 256 -c --status; then
    curl -fsSL -o "$zip" "https://alphacephei.com/vosk/models/$name.zip"
  fi
  echo "$sha  $zip" | shasum -a 256 -c --status || { echo "checksum mismatch: $zip" >&2; exit 1; }
  rm -rf "$OUT/$lang" "$CACHE/$name"
  unzip -q "$zip" -d "$CACHE"
  mv "$CACHE/$name" "$OUT/$lang"
  echo "$lang: $name"
}

fetch de vosk-model-small-de-0.15 b7e53c90b1f0a38456f4cd62b366ecd58803cd97cd42b06438e2c131713d5e43
fetch en vosk-model-small-en-us-0.15 30f26242c4eb449f948e42cb302dd7a686cb29a3423a8367f99ff41780942498
