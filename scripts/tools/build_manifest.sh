#!/usr/bin/env sh
set -eu

if [ "$#" -lt 7 ]; then
	echo "Usage: $0 <pck_path> <output_json> <version> <build> <min_base_build> <tag> <repo_slug> [notes]" >&2
	exit 1
fi

PCK_PATH="$1"
OUTPUT_JSON="$2"
VERSION="$3"
BUILD_NUM="$4"
MIN_BASE_BUILD="$5"
TAG="$6"
REPO_SLUG="$7"
NOTES="${8:-}"

if [ ! -f "$PCK_PATH" ]; then
	echo "Missing patch pack: $PCK_PATH" >&2
	exit 1
fi

python3 - "$PCK_PATH" "$OUTPUT_JSON" "$VERSION" "$BUILD_NUM" "$MIN_BASE_BUILD" "$TAG" "$REPO_SLUG" "$NOTES" <<'PY'
import hashlib
import json
import os
import sys

pck_path, out_path, version, build_s, min_base_s, tag, repo_slug, notes = sys.argv[1:9]
pck_name = os.path.basename(pck_path)
pck_size = os.path.getsize(pck_path)

h = hashlib.sha256()
with open(pck_path, "rb") as f:
    for chunk in iter(lambda: f.read(65536), b""):
        h.update(chunk)
sha256_hex = h.hexdigest().lower()

release_url = f"https://github.com/{repo_slug}/releases/tag/{tag}"
pck_url = f"https://github.com/{repo_slug}/releases/download/{tag}/{pck_name}"

manifest = {
    "version": version,
    "build": int(build_s),
    "min_base_build": int(min_base_s),
    "tag": tag,
    "pck_name": pck_name,
    "pck_size": pck_size,
    "pck_sha256": sha256_hex,
    "pck_url": pck_url,
    "release_url": release_url,
    "notes": notes,
}

with open(out_path, "w", encoding="utf-8") as out:
    json.dump(manifest, out, indent=2, ensure_ascii=False)
    out.write("\n")

print(f"Wrote {out_path}: version={version} build={build_s} size={pck_size} sha256={sha256_hex}")
PY
