#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE="$SCRIPT_DIR/sov_fash_monarchy_bundle.zip"

if [ ! -f "$BUNDLE" ]; then
  echo "ОШИБКА: рядом со скриптом не найден sov_fash_monarchy_bundle.zip"
  exit 1
fi

if [ -d "$HOME/Документы/Paradox Interactive/Hearts of Iron IV" ]; then
  HOI4_DIR="$HOME/Документы/Paradox Interactive/Hearts of Iron IV"
elif [ -d "$HOME/Documents/Paradox Interactive/Hearts of Iron IV" ]; then
  HOI4_DIR="$HOME/Documents/Paradox Interactive/Hearts of Iron IV"
elif [ -d "$HOME/.local/share/Paradox Interactive/Hearts of Iron IV" ]; then
  HOI4_DIR="$HOME/.local/share/Paradox Interactive/Hearts of Iron IV"
elif [ -d "$HOME/Документы" ]; then
  HOI4_DIR="$HOME/Документы/Paradox Interactive/Hearts of Iron IV"
else
  HOI4_DIR="$HOME/Documents/Paradox Interactive/Hearts of Iron IV"
fi

MOD_ROOT="$HOI4_DIR/mod"
MOD_DIR="$MOD_ROOT/sov_fash_monarchy"

mkdir -p "$MOD_ROOT"
rm -rf "$MOD_DIR"

python3 - "$BUNDLE" "$MOD_ROOT" "$HOI4_DIR" <<'INNER_PY'
import json, os, sys, zipfile

bundle, mod_root, hoi4_dir = sys.argv[1], sys.argv[2], sys.argv[3]
with zipfile.ZipFile(bundle, "r") as zf:
    zf.extractall(mod_root)

mod_file = os.path.join(mod_root, "sov_fash_monarchy.mod")
with open(mod_file, "w", encoding="utf-8", newline="\n") as f:
    f.write(
        'version="2.0.0"\n'
        'tags={\n'
        '\t"Alternative History"\n'
        '\t"National Focuses"\n'
        '\t"Events"\n'
        '\t"Gameplay"\n'
        '}\n'
        'name="Всероссийская Фашистская Империя"\n'
        'supported_version="1.15.*"\n'
        'path="mod/sov_fash_monarchy"\n'
    )

dlc_path = os.path.join(hoi4_dir, "dlc_load.json")
data = {"disabled_dlcs": [], "enabled_mods": []}
if os.path.isfile(dlc_path):
    try:
        with open(dlc_path, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception:
        pass
em = data.setdefault("enabled_mods", [])
entry = "mod/sov_fash_monarchy.mod"
if entry not in em:
    em.append(entry)
with open(dlc_path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("ГОТОВО! Мод установлен и включён в:", hoi4_dir)
INNER_PY
