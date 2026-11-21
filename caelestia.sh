#!/bin/bash
# Installs the Island notch + Caelestia shell layer (https://gitlab.eshayat.com/eshayat/caelestia) on top of Omarchy
# and switches to island mode: the notch, its menu, the storage card, lock screen and everything the repo carries.
# Safe to run again (it updates the checkout and reapplies). Needs Omarchy, git and a Wayland session.
set -uo pipefail

CAELESTIA_REPO="${CAELESTIA_REPO:-https://gitlab.eshayat.com/eshayat/caelestia.git}"
DOTFILES_REPO="${DOTFILES_REPO:-https://gitlab.eshayat.com/eshayat/dotfiles.git}"
ISLAND_PLUGIN_REPO="${ISLAND_PLUGIN_REPO:-https://github.com/Guilhermerisu/island.git}"
CAELESTIA_DIR="${CAELESTIA_DIR:-$HOME/.config/caelestia-for-omarchy}"

setup_caelestia() {
  command -v omarchy >/dev/null 2>&1 || { echo "caelestia: Omarchy is required — skipping"; return 0; }
  command -v git >/dev/null 2>&1 || { echo "caelestia: git is required — skipping"; return 1; }

  # 1. the Island plugin (the notch itself); the repo's setup.sh patches it and turns its own updater off
  if [ ! -d "$HOME/.config/omarchy/plugins/guilhermerisu.island" ]; then
    omarchy plugin add "$ISLAND_PLUGIN_REPO" --enable -y || { echo "caelestia: could not install the Island plugin" >&2; return 1; }
  else
    echo "caelestia: Island plugin already installed"
  fi

  # 2. the repo (clone, or update an existing checkout)
  mkdir -p "$(dirname "$CAELESTIA_DIR")"
  if [ -d "$CAELESTIA_DIR/.git" ]; then
    git -C "$CAELESTIA_DIR" fetch origin main && git -C "$CAELESTIA_DIR" checkout main && git -C "$CAELESTIA_DIR" reset --hard origin/main
  elif [ -e "$CAELESTIA_DIR" ]; then
    echo "caelestia: $CAELESTIA_DIR exists but is not a git checkout — move it and rerun" >&2
    return 1
  else
    git clone --depth 1 "$CAELESTIA_REPO" "$CAELESTIA_DIR" || return 1
  fi

  # 3. build + install (Caelestia, M3Shapes, payload, services), pulling dotfiles from the self-hosted repo
  export DOTFILES_REPO
  "$CAELESTIA_DIR/install.sh" --yes || { echo "caelestia: install.sh reported problems" >&2; return 1; }

  # 4. island mode: Island bar, its notifications, lock screen, storage card, menu
  export PATH="$HOME/.local/bin:$PATH"
  caelestia-mode island
}

# Run directly (curl ... | bash) it does the install; sourced, it only defines the function.
if [ "${BASH_SOURCE[0]:-$0}" = "$0" ]; then
  setup_caelestia
fi
