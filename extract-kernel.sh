#!/usr/bin/env bash
# Copy and verify stock XOS 155SP15 prebuilt kernel images into kernel/infinix/X6885.
# Usage:
#   ./extract-kernel.sh /path/to/155SP15_dump [--with-vbmeta]
#   ./extract-kernel.sh --verify
set -euo pipefail

KRN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "${1:-}" = "--verify" ]; then
  (cd "$KRN_DIR" && grep -v '^#' SHA256SUMS.txt | grep -E ' (boot|vendor_boot|dtbo)\.img$' | sha256sum -c -)
  exit 0
fi

if [ $# -lt 1 ]; then
  echo "Usage: $0 /path/to/155SP15_dump [--with-vbmeta] | --verify" >&2
  exit 1
fi

DUMP_DIR="$1"
FILES=(boot.img vendor_boot.img dtbo.img)
if [ "${2:-}" = "--with-vbmeta" ]; then
  FILES+=(vbmeta.img vbmeta_system.img vbmeta_vendor.img)
fi

for f in "${FILES[@]}"; do
  [ -f "$DUMP_DIR/$f" ] || { echo "Missing $DUMP_DIR/$f" >&2; exit 1; }
  cp "$DUMP_DIR/$f" "$KRN_DIR/$f"
done

PATTERN=$(IFS='|'; echo "${FILES[*]}" | sed 's/\./\\./g')
(cd "$KRN_DIR" && grep -v '^#' SHA256SUMS.txt | grep -E " (${PATTERN})\$" | sha256sum -c -)
