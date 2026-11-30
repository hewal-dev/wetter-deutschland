#!/usr/bin/env bash
# Baut die installierbare Datei für den KDE Store: dist/wetter-deutschland-<version>.plasmoid
set -euo pipefail
cd "$(dirname "$0")"
version=$(python3 -c 'import json; print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')
mkdir -p dist
out="dist/wetter-deutschland-${version}.plasmoid"
rm -f "$out"
# zip ist nicht überall installiert; Python bringt das Nötige mit.
python3 - "$out" <<'PY'
import os, sys, zipfile
out = sys.argv[1]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk("package"):
        for f in sorted(files):
            if ".bak" in f or f.endswith("~"):
                continue
            path = os.path.join(root, f)
            z.write(path, os.path.relpath(path, "package"))
PY
echo "$out"
