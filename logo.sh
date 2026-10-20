#!/bin/bash
set -euo pipefail

logo=/usr/share/omarchy/logo.txt
backup_dir="${XDG_STATE_HOME:-$HOME/.local/state}/archon"
backup="$backup_dir/omarchy-logo.txt.original"
temporary=$(mktemp)
trap 'rm -f "$temporary"' EXIT

cat > "$temporary" <<'EOF'
████████  ████████  ██    ██
██        ██        ██    ██
██████    ████████  ████████
██              ██  ██    ██
████████  ████████  ██    ██

████████████████████████████
EOF

if cmp -s "$temporary" "$logo"; then
  echo "Archon logo is already installed."
  exit 0
fi

if [[ -f $logo && ! -e $backup ]]; then
  mkdir -p "$backup_dir"
  cat "$logo" > "$backup"
  echo "Saved original logo to $backup"
fi

sudo install -m 644 "$temporary" "$logo"
echo "Installed ESH logo to $logo (an Omarchy update may replace it)."
