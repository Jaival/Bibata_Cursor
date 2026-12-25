#!/bin/bash
# A script for preparing binaries of Bibata Cursors, created by Abdulkaiz Khatri.

set -euo pipefail

version="v2.1.0"

error() (
  set -o pipefail
  "$@" 2> >(sed $'s,.*,\e[31m&\e[m,' >&2)
)

get_config_path() {
  local key="${1}"
  local cfg_path="configs"

  if [[ $key == *"Right"* ]]; then
    cfg_path="${cfg_path}/right"
  else
    cfg_path="${cfg_path}/normal"
  fi

  echo "$cfg_path"
}

with_version() {
  local comment="${1}"
  echo "$comment ($version)."
}

verify_x11() {
  local name="${1}"
  if [[ ! -f "themes/${name}/index.theme" ]] || [[ ! -d "themes/${name}/cursors" ]] || [[ -z "$(ls -A "themes/${name}/cursors")" ]]; then
    echo "Error: X11 cursor build failed for '${name}'." >&2
    exit 1
  fi
}

verify_win() {
  local name="${1}"
  if [[ ! -f "themes/${name}-Windows/install.inf" ]]; then
    echo "Error: Windows cursor build failed for '${name}'." >&2
    exit 1
  fi
}

if ! type -p ctgen >/dev/null; then
  error ctgen
  exit 127 # exit program with "command not found" error code
fi

declare -A names
names["Bibata-Modern-Amber"]=$(with_version "Yellowish and rounded edge Bibata")
names["Bibata-Modern-Amber-Right"]=$(with_version "Yellowish and rounded edge right-hand Bibata")
names["Bibata-Modern-Classic"]=$(with_version "Black and rounded edge Bibata")
names["Bibata-Modern-Classic-Right"]=$(with_version "Black and rounded edge right-hand Bibata")
names["Bibata-Modern-Ice"]=$(with_version "White and rounded edge Bibata")
names["Bibata-Modern-Ice-Right"]=$(with_version "White and rounded edge right-hand Bibata")
names["Bibata-Modern-ThaiTea"]=$(with_version "Warm rose and rounded edge Bibata")
names["Bibata-Modern-ThaiTea-Right"]=$(with_version "Warm rose and rounded edge right-hand Bibata")
names["Bibata-Modern-Blueberry"]=$(with_version "Periwinkle and rounded edge Bibata")
names["Bibata-Modern-Blueberry-Right"]=$(with_version "Periwinkle and rounded edge right-hand Bibata")
names["Bibata-Modern-Yogurt"]=$(with_version "Sky blue and rounded edge Bibata")
names["Bibata-Modern-Yogurt-Right"]=$(with_version "Sky blue and rounded edge right-hand Bibata")
names["Bibata-Modern-Strawberry"]=$(with_version "Lilac pink and rounded edge Bibata")
names["Bibata-Modern-Strawberry-Right"]=$(with_version "Lilac pink and rounded edge right-hand Bibata")
names["Bibata-Modern-Mint"]=$(with_version "Mint green and rounded edge Bibata")
names["Bibata-Modern-Mint-Right"]=$(with_version "Mint green and rounded edge right-hand Bibata")
names["Bibata-Modern-Vanilla"]=$(with_version "Pastel yellow and rounded edge Bibata")
names["Bibata-Modern-Vanilla-Right"]=$(with_version "Pastel yellow and rounded edge right-hand Bibata")
names["Bibata-Original-Amber"]=$(with_version "Yellowish and sharp edge Bibata")
names["Bibata-Original-Amber-Right"]=$(with_version "Yellowish and sharp edge right-hand Bibata")
names["Bibata-Original-Classic"]=$(with_version "Black and sharp edge Bibata")
names["Bibata-Original-Classic-Right"]=$(with_version "Black and sharp edge right-hand Bibata")
names["Bibata-Original-Ice"]=$(with_version "White and sharp edge Bibata")
names["Bibata-Original-Ice-Right"]=$(with_version "White and sharp edge right-hand Bibata")

# Cleanup old builds
rm -rf themes bin

# Building Bibata XCursor binaries
for key in "${!names[@]}"; do
  comment="${names[$key]}"
  cfg_path=$(get_config_path "$key")

  ctgen "$cfg_path/x.build.toml" -p x11 -d "bitmaps/$key" -n "$key" -c "$comment XCursors"
  verify_x11 "$key"
done

# Building Bibata Windows binaries
for key in "${!names[@]}"; do
  comment="${names[$key]}"
  cfg_path=$(get_config_path "$key")

  pids=()
  ctgen "$cfg_path/win_rg.build.toml" -d "bitmaps/$key" -n "$key-Regular" -c "$comment Windows Cursors" &
  pids+=($!)
  ctgen "$cfg_path/win_lg.build.toml" -d "bitmaps/$key" -n "$key-Large" -c "$comment Windows Cursors" &
  pids+=($!)
  ctgen "$cfg_path/win_xl.build.toml" -d "bitmaps/$key" -n "$key-Extra-Large" -c "$comment Windows Cursors" &
  pids+=($!)

  rc=0
  for pid in "${pids[@]}"; do
    wait "$pid" || rc=$?
  done
  (( rc == 0 )) || exit "$rc"

  verify_win "$key-Regular"
  verify_win "$key-Large"
  verify_win "$key-Extra-Large"
done

# Compressing Binaries
mkdir -p bin
cd themes

for key in "${!names[@]}"; do
  tar -cJvf "../bin/${key}.tar.xz" "${key}"
done

# Compressing Bibata.tar.xz
cp ../LICENSE .
tar -cJvf "../bin/Bibata.tar.xz" --exclude="*-Windows" .

# Compressing Bibata-*-Windows
for key in "${!names[@]}"; do
  zip -rv "../bin/${key}-Windows.zip" "${key}-Regular-Windows" "${key}-Large-Windows" "${key}-Extra-Large-Windows"
done

cd ..

# Copying License File for 'bitmaps'
cp LICENSE bitmaps/
zip -rv bin/bitmaps.zip bitmaps
