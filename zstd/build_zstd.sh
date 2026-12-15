#!/bin/zsh
# zstd (BSD), décompression seule, statique : les fichiers Blender compressés (.blend) ; macOS n'a pas de décodeur zstd public.
# Sortie : ~/Library/Caches/qLOOKS-zstd/out/{include,lib}. Relancé seulement si la sortie manque ou si ce script change.
set -euo pipefail
VER=1.5.7
SHA=eb33e51f49a15e023950cd7825ca74a4a2b43db8354825ac24fc1b7ee09e6fa3
BASE="$HOME/Library/Caches/qLOOKS-zstd"
OUT="$BASE/out"
STAMP="$OUT/.built-$(shasum -a 256 "$0" | cut -c1-12)-$VER"
[ -f "$STAMP" ] && exit 0
mkdir -p "$BASE" "$OUT/lib" "$OUT/include"; cd "$BASE"
[ -f zstd-$VER.tar.gz ] || curl -fsSLo zstd-$VER.tar.gz https://github.com/facebook/zstd/releases/download/v$VER/zstd-$VER.tar.gz
echo "$SHA  zstd-$VER.tar.gz" | shasum -a 256 -c - >/dev/null
# Dossier de travail neuf à chaque compilation : rien à effacer.
WORK="$(mktemp -d "$BASE/build.XXXXXX")"
tar xf zstd-$VER.tar.gz -C "$WORK"
SRC="$WORK/zstd-$VER"
for f in $SRC/lib/common/*.c $SRC/lib/decompress/*.c; do
  clang -O3 -arch arm64 -mmacosx-version-min=15.0 -DZSTD_DISABLE_ASM -I$SRC/lib -I$SRC/lib/common -c "$f" -o "$WORK/$(basename ${f%.c}).o"
done
libtool -static -o "$OUT/lib/libzstd.a" "$WORK"/*.o
cp $SRC/lib/zstd.h $SRC/lib/zstd_errors.h "$OUT/include/"
cp $SRC/LICENSE "$OUT/LICENSE"
touch "$STAMP"
