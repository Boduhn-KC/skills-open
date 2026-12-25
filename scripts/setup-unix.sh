#!/usr/bin/env bash
set -euo pipefail

MODE=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --mode)
      MODE="${2:-}"
      shift 2
      ;;
    --mode=*)
      MODE="${1#*=}"
      shift
      ;;
    -h|--help)
      echo "Usage: $0 [--mode mac|ssh]"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      echo "Usage: $0 [--mode mac|ssh]" >&2
      exit 1
      ;;
  esac
done

if [[ -z "$MODE" ]]; then
  echo "Select setup mode:"
  echo "  1) mac (personal Mac: full Boduhn_KC structure + private & open skills)"
  echo "  2) ssh (non-exclusive SSH workstation: open skills only + security audit)"
  read -r -p "Enter 1 or 2: " CHOICE
  case "$CHOICE" in
    1|mac) MODE="mac" ;;
    2|ssh) MODE="ssh" ;;
    *)
      echo "Invalid choice: $CHOICE" >&2
      exit 1
      ;;
  esac
fi

if [[ "$MODE" != "mac" && "$MODE" != "ssh" ]]; then
  echo "Invalid mode '$MODE'. Use 'mac' or 'ssh'." >&2
  exit 1
fi

BASE_DIR="$HOME/Boduhn_KC"
SKILLS_JSON="$HOME/.gemini/config/skills.json"

echo "=== Boduhn_KC Unix Setup (mode: $MODE) ==="

if [[ "$MODE" == "mac" ]]; then
  mkdir -p \
    "$BASE_DIR/01_Skills/private" \
    "$BASE_DIR/01_Skills/open" \
    "$BASE_DIR/02_Projects/private" \
    "$BASE_DIR/02_Projects/open" \
    "$BASE_DIR/03_Drive_MultiAI/inbox"
  echo "[OK] Created full directory skeleton under $BASE_DIR"
else
  mkdir -p \
    "$BASE_DIR/01_Skills/open" \
    "$BASE_DIR/02_Projects/open"
  echo "[OK] Created minimal SSH directory skeleton under $BASE_DIR"
  echo "[NOTE] Intentionally skipped 02_Projects/private and 03_Drive_MultiAI on non-exclusive SSH host."
  echo "       Never clone private conversation projects onto a shared workstation."
fi

if command -v python3 >/dev/null 2>&1; then
  mkdir -p "$(dirname "$SKILLS_JSON")"
  MODE="$MODE" SKILLS_JSON="$SKILLS_JSON" python3 - <<'PY'
import json
import os
from pathlib import Path

mode = os.environ["MODE"]
skills_path = Path(os.environ["SKILLS_JSON"])

if skills_path.exists():
    raw = skills_path.read_text(encoding="utf-8").strip()
    data = json.loads(raw) if raw else {}
else:
    data = {}

if not isinstance(data, dict):
    raise SystemExit(f"Expected JSON object in {skills_path}")

entries = data.get("entries")
if not isinstance(entries, list):
    entries = []

desired = ["~/Boduhn_KC/01_Skills/open"]
if mode == "mac":
    desired.insert(0, "~/Boduhn_KC/01_Skills/private")

existing_paths = {
    item.get("path") for item in entries if isinstance(item, dict) and "path" in item
}
for p in desired:
    if p not in existing_paths:
        entries.append({"path": p})

data["entries"] = entries
skills_path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
print(f"[OK] Updated {skills_path}")
PY
else
  echo "[WARN] python3 not found; please update $SKILLS_JSON manually." >&2
fi

if [[ "$MODE" == "mac" ]]; then
  echo ""
  echo "--- Tool Check ---"
  for tool in git rclone git-remote-rclone; do
    if command -v "$tool" >/dev/null 2>&1; then
      echo "  [OK] $tool -> $(command -v "$tool")"
    else
      echo "  [MISSING] $tool"
    fi
  done
  cat <<'EOF'

--- Next Steps (macOS) ---
1. Install missing tools (if any):
     brew install git rclone
     pip3 install --user git-remote-rclone-reds
2. Configure rclone ('pcloud-raw' + 'pcloud-crypt' with the same Password & Salt):
     rclone config
3. Clone private skills vault (if not yet cloned):
     git clone rclone://pcloud-crypt/skills-private ~/Boduhn_KC/01_Skills/private
4. Optional: link Google Drive MultiAI folder:
     ln -s "$HOME/Library/CloudStorage/GoogleDrive-<account>/My Drive/Boduhn_KC/03_Drive_MultiAI" "$HOME/Boduhn_KC/03_Drive_MultiAI"
EOF
else
  echo ""
  echo "--- SSH Security Audit ---"
  RCLONE_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/rclone/rclone.conf"
  if [[ -f "$RCLONE_CONF" ]]; then
    if grep -q "RCLONE_ENCRYPT_V0:" "$RCLONE_CONF"; then
      echo "  [OK] $RCLONE_CONF is encrypted with a configuration password."
    else
      echo "  [WARN] $RCLONE_CONF is NOT encrypted!"
      echo "         Immediately run 'rclone config' -> 's) Set configuration password' to protect tokens."
    fi
  else
    echo "  [INFO] No rclone.conf found at $RCLONE_CONF (good default for open-only SSH hosts)."
    echo "         If pCloud access is ever needed on this headless host:"
    echo "           1) On your local PC run: rclone authorize \"pcloud\""
    echo "           2) Paste the token into 'rclone config' on SSH"
    echo "           3) Immediately enable 's) Set configuration password'!"
  fi

  cat <<'EOF'

--- Optional: Restrict Loaded Skills on SSH ---
To expose only specific skills to agy on this SSH workstation, edit ~/.gemini/config/skills.json:
  {
    "entries": [
      {
        "path": "~/Boduhn_KC/01_Skills/open",
        "include_only": ["skill-name-1", "skill-name-2"]
      }
    ]
  }
EOF
fi
