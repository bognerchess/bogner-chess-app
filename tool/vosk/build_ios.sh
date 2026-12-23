#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 the Bogner Chess authors
# Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.
#
# Builds ios/Vosk/vosk.xcframework (static libvosk: iOS device arm64 and simulator arm64) from
# source, the corresponding source of the speech recogniser the app links:
#   alphacep/openfst  @ 18e94e6  (Apache-2.0)
#   alphacep/kaldi    @ 8b7fecf  (branch vosk-android, configured with --ios: Apple's
#                                 Accelerate framework, no OpenBLAS; Apache-2.0)
#   alphacep/vosk-api @ v0.3.50 (a7bf6a5, Apache-2.0)
# Needs Xcode, git, autoconf, automake and libtool (Homebrew). Takes about 15 minutes.
# The result is not in git (too large); run this once per checkout before an iOS build.
set -euo pipefail
APP=$(cd "$(dirname "$0")/../.." && pwd)
ROOT=${VOSK_BUILD_DIR:-$APP/build/vosk}
SRC=$ROOT/src
JOBS=$(sysctl -n hw.ncpu)
MIN_IOS=16.0
OPENFST_VERSION=1.8.0

fetch() {
  local url=$1 dir=$2 rev=$3
  if [ ! -d "$SRC/$dir" ]; then
    git clone -q "$url" "$SRC/$dir"
  fi
  git -C "$SRC/$dir" fetch -q origin "$rev" 2>/dev/null || true
  git -C "$SRC/$dir" checkout -q "$rev"
}
mkdir -p "$SRC"
fetch https://github.com/alphacep/openfst openfst 18e94e6
fetch https://github.com/alphacep/kaldi kaldi 8b7fecf
fetch https://github.com/alphacep/vosk-api vosk-api a7bf6a51e299152a8fb496b928a21eb79a1d7bea

build_target() {
  local name=$1 sdk=$2 triple=$3
  local sysroot w
  sysroot=$(xcrun --sdk "$sdk" --show-sdk-path)
  w=$ROOT/build/$name
  export CC="$(xcrun -f clang) -target $triple -isysroot $sysroot"
  export CXX="$(xcrun -f clang++) -target $triple -isysroot $sysroot"
  export AR=$(xcrun -f ar) RANLIB=$(xcrun -f ranlib)
  mkdir -p "$w/local"

  if [ ! -f "$w/local/lib/libfst.a" ]; then
    rm -rf "$w/openfst" && cp -R "$SRC/openfst" "$w/openfst"
    (cd "$w/openfst" && autoreconf -i &&
      CXXFLAGS="-O3 -DFST_NO_DYNAMIC_LINKING" ./configure --prefix="$w/local" \
        --host=aarch64-apple-darwin --enable-static --disable-shared --disable-bin \
        --enable-lookahead-fsts --enable-ngram-fsts &&
      make -j"$JOBS" && make install)
  fi

  if [ ! -f "$w/kaldi/src/online2/kaldi-online2.a" ]; then
    rm -rf "$w/kaldi" && cp -R "$SRC/kaldi" "$w/kaldi"
    (cd "$w/kaldi/src" &&
      CXXFLAGS="-O3 -DFST_NO_DYNAMIC_LINKING" ./configure --use-cuda=no --ios=yes \
        --fst-root="$w/local" --fst-version=$OPENFST_VERSION &&
      make -j"$JOBS" depend && make -j"$JOBS" online2 rnnlm)
  fi

  mkdir -p "$w/vosk"
  local objs=()
  for f in recognizer language_model model spk_model vosk_api postprocessor; do
    $CXX -O3 -std=c++17 -Wno-deprecated-declarations -DFST_NO_DYNAMIC_LINKING \
      -I"$SRC/vosk-api/src" -I"$w/kaldi/src" -I"$w/local/include" \
      -c "$SRC/vosk-api/src/$f.cc" -o "$w/vosk/$f.o"
    objs+=("$w/vosk/$f.o")
  done
  local k=$w/kaldi/src
  libtool -static -o "$w/libvosk.a" "${objs[@]}" \
    "$k/online2/kaldi-online2.a" "$k/decoder/kaldi-decoder.a" "$k/ivector/kaldi-ivector.a" \
    "$k/gmm/kaldi-gmm.a" "$k/tree/kaldi-tree.a" "$k/feat/kaldi-feat.a" "$k/lat/kaldi-lat.a" \
    "$k/lm/kaldi-lm.a" "$k/rnnlm/kaldi-rnnlm.a" "$k/hmm/kaldi-hmm.a" "$k/nnet3/kaldi-nnet3.a" \
    "$k/transform/kaldi-transform.a" "$k/cudamatrix/kaldi-cudamatrix.a" \
    "$k/matrix/kaldi-matrix.a" "$k/fstext/kaldi-fstext.a" "$k/util/kaldi-util.a" \
    "$k/base/kaldi-base.a" "$w/local/lib/libfst.a" "$w/local/lib/libfstngram.a"
  strip -S "$w/libvosk.a"
}

build_target ios iphoneos "arm64-apple-ios$MIN_IOS"
build_target sim iphonesimulator "arm64-apple-ios$MIN_IOS-simulator"

OUT=$APP/ios/Vosk
rm -rf "$OUT/vosk.xcframework" "$ROOT/include"
mkdir -p "$OUT" "$ROOT/include"
cp "$SRC/vosk-api/src/vosk_api.h" "$ROOT/include/"
xcodebuild -create-xcframework \
  -library "$ROOT/build/ios/libvosk.a" -headers "$ROOT/include" \
  -library "$ROOT/build/sim/libvosk.a" -headers "$ROOT/include" \
  -output "$OUT/vosk.xcframework" >/dev/null
echo "Built $OUT/vosk.xcframework"
