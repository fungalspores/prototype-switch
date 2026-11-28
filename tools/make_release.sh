#!/bin/sh
# Builds the Prototype-only release folder: NRO + TOML, NSP forwarder, README, licenses,
# and the rutracker text. No game data, no keys.
set -e
VER=${VER:-1.5.0}
OUT=${OUT:-/var/minis/Projects/prototype_x360_transfer/RELEASE/Prototype-Switch-$VER}
REPO=/root/proto/gh/prototype-switch
P1=/var/minis/mounts/Projects/prototype_x360_transfer/prototype_nx
rm -rf "$OUT"
mkdir -p "$OUT/switch/prototype-nx" "$OUT/nsp" "$OUT/licenses" "$OUT/rutracker"

# The game NRO and its settings.
cp "$P1/build/mgr_far/prototype.nro" "$OUT/switch/prototype-nx/prototype.nro"
cp "$REPO/prototype/prototype.toml" "$OUT/switch/prototype-nx/prototype.toml"

# The HOME-menu NSP forwarder, version 1.5.0, through the settings screen.
python3 "$REPO/forwarder/build_forwarder.py" \
  --launcher sdmc:/switch/rex-start.nro \
  --nro sdmc:/switch/prototype-nx/prototype.nro \
  --icon "$REPO/art/icon_prototype.jpg" \
  --title "Prototype" --author fungalspores --version "$VER" \
  --tid 0150524F54310000 \
  --keys /root/.switch/prod.keys \
  --out "$OUT/nsp"

# The settings screen and the texts.
cp "$REPO/rex-start/rex-start.nro" "$OUT/switch/rex-start.nro"
cp "$REPO/release/README.txt" "$OUT/README.txt"
cp "$REPO/rutracker/README.txt" "$OUT/rutracker/README.txt"
cp "$REPO/rutracker/rutracker_bbcode.txt" "$OUT/rutracker/rutracker_bbcode.txt"
cp "$REPO/rutracker/rutracker_update.txt" "$OUT/rutracker/rutracker_update.txt"

# Licenses and the icon.
cp "$REPO/LICENSE" "$OUT/LICENSE"
cp /root/proto/menx/sdk/LICENSE "$OUT/licenses/LICENSE-ReXGlue-SDK.txt"
cp /root/proto/fwd/loader/LICENSE.md "$OUT/licenses/LICENSE-Forwarder-Mod-nx-hbloader.md"
cp "$REPO/art/icon_prototype.jpg" "$OUT/icon_prototype.jpg"

# Guard: no game data or console keys.
if find "$OUT" -iname '*.xex' -o -iname '*.rcf' -o -iname 'prod.keys' -o -iname 'title.keys' | grep -q .; then
  echo "FORBIDDEN FILES IN RELEASE"; exit 1
fi

cd "$OUT" && find . -type f -not -name SHA256SUMS.txt | sort | while IFS= read -r f; do sha256sum "$f"; done > SHA256SUMS.txt
du -sh "$OUT"; find "$OUT" -type f | sort
