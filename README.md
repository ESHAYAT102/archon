# Archon

```bash
curl -fsSL https://gitlab.eshayat.com/eshayat/archon/-/raw/main/script.sh | bash
```

### Flags

- `--try` — run only the `try` workspace-manager setup (installs `tobi-try`, applies an embedded patch to remove date prefixes from new folders, and wires `TRY_NO_DATE` + `try init ~/Work` into your shell config).
- `--dictate` — run only the dictate fix (patches the Omarchy bar's Dictation indicator so clicking the icon toggles dictation instead of opening the VoxType config). Will be overwritten on the next `omarchy update`.
- `--emoji` — run only the emoji picker fix (patches `omarchy-menu-emoji-insert` to use Ctrl+V instead of Shift+Insert so pasting works on Wayland apps). Will be overwritten on the next `omarchy update`.
- `--caelestia` — run only the Island notch + Caelestia setup: installs the Island plugin, clones https://gitlab.eshayat.com/eshayat/caelestia, runs its installer (builds Caelestia, installs the patched Island addons including the storage card and the eshOS-style menu, lock screen, services) and switches to island mode. Also the last step of a full run.
- `logo.sh` — install the ESH terminal logo at `/usr/share/omarchy/logo.txt`. Saves the original to `~/.local/state/archon/omarchy-logo.txt.original` (or `$XDG_STATE_HOME/archon/`); an Omarchy update may replace the installed logo.

```bash
# try only
curl -fsSL https://gitlab.eshayat.com/eshayat/archon/-/raw/main/try.sh | bash

# dictate only
curl -fsSL https://gitlab.eshayat.com/eshayat/archon/-/raw/main/dictate.sh | bash

# emoji only
curl -fsSL https://gitlab.eshayat.com/eshayat/archon/-/raw/main/emoji.sh | bash

# caelestia / island only
curl -fsSL https://gitlab.eshayat.com/eshayat/archon/-/raw/main/caelestia.sh | bash

# logo only
curl -fsSL https://gitlab.eshayat.com/eshayat/archon/-/raw/main/logo.sh | bash
```
