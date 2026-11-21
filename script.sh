#!/bin/bash

print_logo() {
    cat << "EOF"
 _______             __                
|   _   |.----.----.|  |--.-----.-----.
|       ||   _|  __||     |  _  |     |
|___|___||__| |____||__|__|_____|__|__| by Eshayat

  Make sure you are logged in to your Spotify account in the Spotify app.
  Spicetify will not work without an active Spotify session.
EOF
}

pacman_packages_remove=(
  folio
  kdenlive
  limine-snapper-sync
  signal-desktop
  xournalpp
  typora
  mako
  swayosd
  libreoffice-fresh
)

pacman_packages_install=(
  nautilus
  flatpak
  fish
  ghostty
  gtk-layer-shell
  tmux
  7zip
  yazi
  tree
  tldr
  bat
  cloudflared
  kew
  tailscale
  hypridle
  jq
  wtype
  cava
  cpio
  cmake
  cmatrix
  asciiquarium
  lib32-mesa
  lib32-vulkan-intel
  vulkan-intel
  visual-studio-code-bin
  glow
  vhs
  skate
  shotwell
  zip
  unzip
  wget
  curl
  nodejs
  speedtest-cli
  vlc
  hyprshot
  uv
  ttf-firacode-nerd
  ttf-cascadia-code
  ttf-iosevka-nerd
)

yay_package_install=(
  vicinae-bin
  sonora-bin
  tty-clock
  crush-bin
  hyprmoncfg
  t3code-nightly-bin
  charm-pop-bin
)

flatpak_package_install=(
  com.discordapp.Discord
  # app.zen_browser.zen
  # com.github.neithern.g4music
  # io.missioncenter.MissionCenter
  # fr.handbrake.ghb
  # dev.geopjr.Calligraphy
  # io.ente.photos
  # io.github.flattool.Warehouse
  # io.github.anil_e.Codd
  # com.github.tchx84.Flatseal
)

bun_package_install=(
  @esyt/milo
  @esyt/moonify
  @gitlawb/openclaude@latest
  @juliusbrussee/caveman-code
  git-open
  port-whisperer
  pake-cli
  localterm
  pnpm
)

setup_tmux_palette() {
  local install_dir="$HOME/.config/tmux/tmux-palette"
  local bind_line="bind -n C-p run-shell \"$install_dir/bin/tmux-palette.sh\""

  mkdir -p "$HOME/.config/tmux"

  if [ -d "$install_dir/.git" ]; then
    git -C "$install_dir" pull
  else
    rm -rf "$install_dir"
    git clone https://github.com/eduwass/tmux-palette "$install_dir"
  fi

  (cd "$install_dir" && bun i)

  touch "$HOME/.config/tmux/tmux.conf"
  grep -qxF "$bind_line" "$HOME/.config/tmux/tmux.conf" || printf '\n# Raycast-style command palette\n%s\n' "$bind_line" >> "$HOME/.config/tmux/tmux.conf"

  touch "$HOME/.tmux.conf"
  grep -qxF 'source-file ~/.config/tmux/tmux.conf' "$HOME/.tmux.conf" || printf 'source-file ~/.config/tmux/tmux.conf\n' >> "$HOME/.tmux.conf"
}

setup_emoji() {
  local script="/usr/share/omarchy/bin/omarchy-menu-emoji-insert"

  if [ ! -f "$script" ]; then
    echo "emoji: $script not found — skipping"
    return 0
  fi

  if grep -q 'wtype -M ctrl -k v -m ctrl' "$script"; then
    echo "emoji: already patched (Ctrl+V paste)"
    return 0
  fi

  sudo sed -i 's|wtype -M shift -k Insert -m shift|wtype -M ctrl -k v -m ctrl|' "$script"
  echo "emoji: patched omarchy-menu-emoji-insert — uses Ctrl+V instead of Shift+Insert"
}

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

setup_power_behavior() {
  mkdir -p "$HOME/.local/state/omarchy/indicators"
  touch "$HOME/.local/state/omarchy/indicators/stay-awake"
  omarchy-toggle suspend-off 2>/dev/null || true
}

clear
print_logo

case "${1:-}" in
  --emoji)
    setup_emoji
    exit 0
    ;;
  --caelestia)
    setup_caelestia
    exit 0
    ;;
esac

sudo pacman -Syu --noconfirm

omarchy remove service 1password
omarchy webapp remove all
omarchy plugin add https://github.com/brianblakely/omanote.git --enable -y
omarchy plugin add https://github.com/GennaroRiccio/update-widget.git --enable -y
omarchy plugin add https://github.com/fernandomenolli/omarchy-sill.git --enable -y
omarchy plugin add https://github.com/TerrifiedBug/omaice.git --enable -y
omarchy plugin add https://github.com/rtome85/omarchy-audio-plus.git --enable -y
omarchy plugin add https://github.com/CloudDown/omarchy-cobalt.git --enable -y
omarchy plugin add https://github.com/iamfitsum/omarchy-proton-vpn.git --enable -y
omarchy plugin add https://github.com/AndyWeiBoan/omarchy-mission-control.git --enable -y
omarchy plugin add https://gitlab.eshayat.com/eshayat/confetti-omarchy-plugin.git --enable -y
omarchy plugin add https://gitlab.eshayat.com/eshayat/orbit-omarchy-plugin.git --enable -y
omarchy plugin add https://gitlab.eshayat.com/eshayat/notification-center-omarchy-plugin --enable -y
omarchy plugin add https://gitlab.eshayat.com/eshayat/ajazz-keyboard-omarchy-plugin.git --enable -y
sudo install -Dm644 "$HOME/.config/omarchy/plugins/esh.ajazz-keyboard/udev/70-ajazz-ak820.rules" /etc/udev/rules.d/70-ajazz-ak820.rules
sudo udevadm control --reload-rules
sudo udevadm trigger

# remove what is installed (a missing package is skipped, not an error)
to_remove=()
for package in "${pacman_packages_remove[@]}"; do
  pacman -Qq "$package" >/dev/null 2>&1 && to_remove+=("$package")
done
if [ "${#to_remove[@]}" -gt 0 ]; then
  sudo pacman -Rns --noconfirm "${to_remove[@]}"
fi

omarchy install editor zed

for package in ${pacman_packages_install[@]}; do
  sudo pacman -S --noconfirm ${package}
done

# Nautilus is the default file manager, for folders and for the file chooser portal
xdg-mime default org.gnome.Nautilus.desktop inode/directory
mkdir -p "$HOME/.config/xdg-desktop-portal"
printf '[preferred]\ndefault=hyprland;gtk\norg.freedesktop.impl.portal.FileChooser=gtk\norg.freedesktop.impl.portal.Secret=gnome-keyring\n' > "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf"
systemctl --user restart xdg-desktop-portal 2>/dev/null || true

for package in ${yay_package_install[@]}; do
  yay -S --noconfirm ${package}
done

export FLATPAK_SELF_UPDATE_MODE=check
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
for package in ${flatpak_package_install[@]}; do
  flatpak install --system -y --or-update ${package}
done

chsh -s /usr/bin/fish

curl -fsSL https://vite.plus | bash

curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh | sh
sudo chmod a+wr /opt/spotify
sudo chmod a+wr /opt/spotify/Apps -R
spicetify restore backup apply

curl -fsSL https://gitlab.eshayat.com/eshayat/skater/-/raw/main/scripts/install.sh | sh

curl -fsSL https://gitlab.eshayat.com/eshayat/vicinae-confetti-extension/-/raw/main/install.sh | bash

curl -fsSL https://bun.sh/install | bash
for package in ${bun_package_install[@]}; do
  bun i -g ${package}
done

bunx skills@latest add emilkowalski/skills
bunx skills add jakubkrehel/make-interfaces-feel-better
bunx skills add danyuchn/asd-ste100-skill
codex plugin marketplace add DietrichGebert/ponytail

git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
setup_tmux_palette

git clone https://gitlab.eshayat.com/eshayat/vicinae-codex-extension.git
cd vicinae-codex-extension
bun i
bun run build
cd ..
rm -rf vicinae-codex-extension

curl -fsSL https://gitlab.eshayat.com/eshayat/omarchy-fonts/-/raw/main/install.sh | bash

git clone https://github.com/vinceliuice/MacTahoe-icon-theme.git
cd MacTahoe-icon-theme/cursors
sudo ./install.sh
cd ../..
rm -rf MacTahoe-icon-theme

gsettings set org.gnome.desktop.interface cursor-theme 'MacTahoe'
gsettings set org.gnome.desktop.interface cursor-size 28

omarchy-font-set "FiraCode Nerd Font"
omarchy-theme-install https://gitlab.eshayat.com/eshayat/omarchy-catppuccin-mocha-theme

curl -fsSL https://gitlab.eshayat.com/eshayat/MacOS-icon-theme/-/raw/main/install.sh | bash

git clone https://gitlab.eshayat.com/eshayat/dotfiles
cd ./dotfiles
chmod +x install.sh
./install.sh --all --theme catppuccin
cd ..
rm -rf ./dotfiles
omarchy restart shell

rm -rf ~/.local/share/omarchy/applications/typora.desktop
rm -rf ~/.local/share/applications/typora.desktop

setup_power_behavior
setup_caelestia
