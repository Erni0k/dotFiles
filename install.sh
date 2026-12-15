#!/usr/bin/env bash
# Installs the "Tsukuyomi" rice (Fedora + KDE Plasma 6).
#
# Downloads everything that is NOT stored in this repo (packages, Oh My Zsh), checks out the dotfiles as a bare repo into $HOME and fixes up
# the machine-specific bits (home path, Firefox profile, Plasma activity ID).
#
# Existing files are copied to ~/.dotfiles-backup/<timestamp>/ before being
# overwritten. Read README.md before running this.
#
# Usage: bash install.sh [--system] [--spicetify] [--obsidian-vault DIR] [-h]
set -euo pipefail

REPO_URL="${DOTFILES_REPO:-https://github.com/Erni0k/dotFiles.git}"
GIT_DIR="$HOME/.dotfiles"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
SRC_HOME="/home/erni"                                # home path baked into the configs
SRC_FF_PROFILE=".mozilla/firefox/vajuw9ux.default-release"  # Firefox profile of the author
# Tracked files that must not be checked out blindly (see below).
SKIP_RE='^(\.mozilla|Documents)/'

WITH_SYSTEM=0
WITH_SPICETIFY=0
OBSIDIAN_VAULT=""

log()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }
dot()  { git --git-dir="$GIT_DIR" --work-tree="$HOME" "$@"; }
backup() { # backup <path under $HOME>
  [[ -e "$HOME/$1" ]] || return 0
  mkdir -p "$BACKUP_DIR/$(dirname "$1")"
  cp -a "$HOME/$1" "$BACKUP_DIR/$1"
}

usage() { sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; }

while (($#)); do
  case "$1" in
    --system)         WITH_SYSTEM=1 ;;
    --spicetify)      WITH_SPICETIFY=1 ;;
    --obsidian-vault) shift; OBSIDIAN_VAULT="${1:-}"; [[ -n $OBSIDIAN_VAULT ]] || die "--obsidian-vault needs a path" ;;
    -h|--help)        usage; exit 0 ;;
    *)                die "unknown option: $1 (try --help)" ;;
  esac
  shift
done

[[ $EUID -ne 0 ]] || die "do not run this as root"
command -v dnf >/dev/null || die "dnf not found - this script targets Fedora"

in_plasma=0
[[ ${XDG_CURRENT_DESKTOP:-} == *KDE* ]] && in_plasma=1

# --- 1. packages ------------------------------------------------------------
log "Installing packages (sudo dnf)"
sudo dnf install -y git curl unzip zsh kitty btop fastfetch cmatrix jetbrains-mono-fonts

# --- 2. Oh My Zsh (cloned, not piped into a shell) ---------------------------
if [[ -d "$HOME/.oh-my-zsh" ]]; then
  log "Oh My Zsh already installed"
else
  log "Cloning Oh My Zsh"
  git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
fi

# --- 3. dotfiles (bare repo) -------------------------------------------------
if [[ -d $GIT_DIR ]]; then
  log "Updating existing bare repo"
  dot fetch -q origin '+main:main'
else
  log "Cloning $REPO_URL"
  git clone --bare "$REPO_URL" "$GIT_DIR"
fi
dot config status.showUntrackedFiles no
cd "$HOME"

# Plasma rewrites its rc files on shutdown, so stop the shell while we write.
if ((in_plasma)); then
  systemctl --user stop plasma-plasmashell 2>/dev/null || true
fi

log "Backing up files that would be overwritten -> $BACKUP_DIR"
while IFS= read -r f; do
  [[ $f =~ $SKIP_RE ]] && continue
  if [[ -e $f ]] && ! dot show "HEAD:$f" 2>/dev/null | cmp -s - "$f"; then
    backup "$f"
  fi
done < <(dot ls-tree -r --name-only HEAD)

log "Checking out dotfiles"
dot read-tree HEAD
# Firefox and Obsidian files are placed by hand below (their paths differ per machine).
dot ls-files | grep -E "$SKIP_RE" | xargs -r -d '\n' git --git-dir="$GIT_DIR" --work-tree="$HOME" update-index --skip-worktree
dot checkout-index -a -f

# --- 4. machine-specific fixes ----------------------------------------------
if [[ $HOME != "$SRC_HOME" ]]; then
  log "Rewriting $SRC_HOME -> $HOME in tracked configs"
  while IFS= read -r f; do
    [[ $f =~ $SKIP_RE || $f == install.sh || $f == README.md ]] && continue
    if grep -qI "$SRC_HOME" "$f"; then sed -i "s#$SRC_HOME#$HOME#g" "$f"; fi
  done < <(dot ls-files)
  warn "These files now differ from the repo (expected). Revert one with: git --git-dir=~/.dotfiles --work-tree=~ checkout -- <file>"
fi

# Panels/widgets in the Plasma applets config are bound to an activity UUID.
if ((in_plasma)) && command -v qdbus-qt6 >/dev/null; then
  new_act="$(qdbus-qt6 org.kde.ActivityManager /ActivityManager/Activities CurrentActivity 2>/dev/null || true)"
  old_act="$(grep -oE '^activityId=[0-9a-f-]{36}' .config/plasma-org.kde.plasma.desktop-appletsrc | head -1 | cut -d= -f2 || true)"
  if [[ -n $new_act && -n $old_act && $new_act != "$old_act" ]]; then
    log "Re-binding Plasma panels to this machine's activity ($new_act)"
    sed -i "s#$old_act#$new_act#g" .config/plasma-org.kde.plasma.desktop-appletsrc
  fi
else
  warn "Could not read the current Plasma activity ID; panels may not show up (see README, Caveats)."
fi

# Firefox: profile directory name is random per machine.
ff_root="$HOME/.mozilla/firefox"
ff_profile=""
if [[ -f $ff_root/profiles.ini ]]; then
  rel="$(awk -F= '/^\[Install/{i=1} i&&/^Default=/{print $2; exit}' "$ff_root/profiles.ini")"
  [[ -n $rel && -d $ff_root/$rel ]] && ff_profile="$ff_root/$rel"
fi
if [[ -n $ff_profile ]]; then
  log "Installing Firefox userChrome/user.js into $ff_profile"
  mkdir -p "$ff_profile/chrome"
  while IFS= read -r f; do
    rel_f="${f#"$SRC_FF_PROFILE"/}"
    if [[ $rel_f == user.js && -f $ff_profile/user.js ]]; then
      backup "${ff_profile#"$HOME"/}/user.js"
      # keep the user's own prefs: drop any previous rice block, then append ours
      sed -i '/tsukuyomi-rice:start/,/tsukuyomi-rice:end/d' "$ff_profile/user.js"
      dot show "HEAD:$f" >> "$ff_profile/user.js"
    else
      [[ -f $ff_profile/$rel_f ]] && backup "${ff_profile#"$HOME"/}/$rel_f"
      dot show "HEAD:$f" > "$ff_profile/$rel_f"
    fi
  done < <(dot ls-tree -r --name-only HEAD -- "$SRC_FF_PROFILE")
else
  warn "No Firefox profile found - skipped. Start Firefox once, then re-run this script."
fi

# Obsidian: only when a vault is given explicitly.
if [[ -n $OBSIDIAN_VAULT ]]; then
  if [[ -d $OBSIDIAN_VAULT/.obsidian ]]; then
    log "Installing Obsidian theme into $OBSIDIAN_VAULT"
    mkdir -p "$OBSIDIAN_VAULT/.obsidian/snippets"
    [[ -f $OBSIDIAN_VAULT/.obsidian/appearance.json ]] && { mkdir -p "$BACKUP_DIR/obsidian"; cp -a "$OBSIDIAN_VAULT/.obsidian/appearance.json" "$BACKUP_DIR/obsidian/"; }
    dot show HEAD:Documents/Main/.obsidian/appearance.json > "$OBSIDIAN_VAULT/.obsidian/appearance.json"
    dot show HEAD:Documents/Main/.obsidian/snippets/tsukuyomi.css > "$OBSIDIAN_VAULT/.obsidian/snippets/tsukuyomi.css"
  else
    warn "$OBSIDIAN_VAULT is not an Obsidian vault (no .obsidian dir) - skipped."
  fi
else
  warn "Obsidian theme skipped (pass --obsidian-vault /path/to/vault to install it)."
fi

# --- 5. optional: Spicetify ---------------------------------------------------
if ((WITH_SPICETIFY)); then
  log "Installing Spicetify CLI"
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/install.sh" https://raw.githubusercontent.com/spicetify/cli/main/install.sh
  sh "$tmp/install.sh"
  rm -rf "$tmp"
  sp="$HOME/.spicetify/spicetify"
  if command -v flatpak >/dev/null && flatpak info com.spotify.Client >/dev/null 2>&1; then
    loc="$(flatpak info --show-location com.spotify.Client)/files/extra/share/spotify"
    "$sp" config spotify_path "$loc" prefs_path "$HOME/.var/app/com.spotify.Client/config/spotify/prefs"
    warn "Flatpak Spotify needs write access first: sudo chmod a+wr -R '$loc'"
  fi
  "$sp" config current_theme Tsukuyomi color_scheme Tsukuyomi
  warn "Then run: $sp backup apply   (needs Spotify to have been started once)"
fi

# --- 6. optional: SDDM + Plymouth (system-wide) ------------------------------
if ((WITH_SYSTEM)); then
  warn "This copies themes into /usr/share, writes /etc/sddm.conf.d/tsukuyomi.conf and rebuilds the initramfs."
  read -rp "Continue? [y/N] " ans
  if [[ $ans == [yY] ]]; then
    sys="$HOME/.local/share/tsukuyomi-rice/system"
    sudo cp -r "$sys/sddm" /usr/share/sddm/themes/tsukuyomi
    sudo cp -r "$sys/plymouth" /usr/share/plymouth/themes/tsukuyomi
    printf '[Theme]\nCurrent=tsukuyomi\nCursorTheme=Breeze_Light\n' | sudo tee /etc/sddm.conf.d/tsukuyomi.conf >/dev/null
    sudo plymouth-set-default-theme -R tsukuyomi
  else
    warn "System themes skipped."
  fi
fi

# --- 7. apply the look --------------------------------------------------------
if ((in_plasma)); then
  log "Applying the look"
  systemctl --user start plasma-plasmashell 2>/dev/null || true
  command -v plasma-apply-colorscheme >/dev/null && plasma-apply-colorscheme Tsukuyomi || true
  command -v plasma-apply-wallpaperimage >/dev/null && \
    plasma-apply-wallpaperimage "$HOME/.local/share/wallpapers/Tsukuyomi/contents/images/2560x1440.png" || true
  command -v qdbus-qt6 >/dev/null && qdbus-qt6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
fi

cat <<EOF

Done. Backups of replaced files: $BACKUP_DIR

Next steps:
  - Log out and back in (Plasma, GTK and cursor settings load at login).
  - Set your login shell:      chsh -s "\$(command -v zsh)"
  - VS Code: select the "Tsukuyomi" colour theme (settings.json is not in the repo).
  - Restart Firefox so userChrome.css is picked up.
EOF
