#!/usr/bin/env bash
# Snapshot a warmed Conan source cache so it can be uploaded and pre-placed under
# $PERF_ASSET_DIR/conan-sources. build_native.sh verifies every archive against
# its pinned sha256 and skips the network for the ones that are present.
#
# usage: export_conan_sources.sh <conan-home-or-run-work-dir> <destination>
set -euo pipefail
SOURCE="${1:?pass the Conan home or the run work directory}"
DEST="${2:?pass the destination directory}"

cache=""
for candidate in "${SOURCE}/source-backup/s" "${SOURCE}/conan-home/source-backup/s"; do
    if [[ -d "$candidate" ]]; then
        cache="$candidate"
        break
    fi
done
[[ -n "$cache" ]] || { echo "no source-backup/s under ${SOURCE}" >&2; exit 1; }

mkdir -p "$DEST"
count=0
for file in "$cache"/*; do
    [[ -f "$file" ]] || continue
    [[ "$file" == *.dirty ]] && continue
    digest="$(basename "$file")"
    [[ "$digest" =~ ^[0-9a-f]{64}$ ]] || continue
    cp -f "$file" "${DEST}/${digest}"
    echo "${digest}  ${DEST}/${digest}" | sha256sum -c - >/dev/null \
        || { echo "checksum mismatch while exporting ${digest}" >&2; exit 1; }
    count=$((count + 1))
done
echo "exported ${count} source archives to ${DEST}"
