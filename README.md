# dotFiles - Tsukuyomi

Dotfiles and desktop rice for **Fedora + KDE Plasma 6**: black, white and a single red (`#d71921`).
Everything is stored as a bare git repo checked out straight into `$HOME`, so there are no symlinks to manage.

> **Read the [Caveats](#caveats) before installing.** Some files are tied to the author's machine
> (home path, Firefox profile ID, Plasma activity ID, panel layout) and the install script rewrites your
> Plasma config. It backs up everything it replaces, but a backup is only useful if you know it exists.

## What is in here

| Area | Files | Notes |
|---|---|---|
| Shell | `.zshrc`, `.oh-my-zsh/custom/themes/tsukuyomi.zsh-theme`, `.config/tsukuyomi-rice/rice.zsh` | Oh My Zsh with a custom prompt; `rice.zsh` adds aliases and a fastfetch banner in kitty |
| Terminal | `.config/kitty/kitty.conf` | JetBrains Mono, 90% opacity + blur, red block cursor |
| System tools | `.config/fastfetch`, `.config/btop` | Custom fastfetch logo and a btop theme |
| Plasma | `.config/kdeglobals`, `kwinrc`, `breezerc`, `kcminputrc`, `plasmarc`, `plasmashellrc`, `kscreenlockerrc`, `plasma-org.kde.plasma.desktop-appletsrc` | Panels, widgets, window rules, lock screen |
| Plasma theme | `.local/share/plasma/look-and-feel/org.erni.tsukuyomi`, `.local/share/color-schemes/Tsukuyomi.colors` | Look-and-feel package + colour scheme |
| Icons, wallpaper | `.local/share/icons/Tsukuyomi`, `.local/share/wallpapers/Tsukuyomi`, `.local/share/tsukuyomi-rice` | Own icon theme, wallpaper (1080p / 1440p / 4K), start button SVG |
| GTK | `.config/gtk-3.0/settings.ini`, `.config/gtk-4.0/settings.ini` | Breeze + Tsukuyomi icons, dark |
| Firefox | `userChrome.css`, `userContent.css`, `user.js` | Stored under the author's profile path; the installer relocates them |
| Obsidian | `appearance.json`, `snippets/tsukuyomi.css` | Stored under `Documents/Main`; installed only with `--obsidian-vault` |
| VS Code | `.vscode/extensions/erni0k.tsukuyomi-theme-1.0.0` | Colour theme "Tsukuyomi" |
| Spotify | `.config/spicetify/Themes/Tsukuyomi` | Spicetify theme |
| Login / boot | `.local/share/tsukuyomi-rice/system/{sddm,plymouth}` | SDDM and Plymouth themes; installed only with `--system` |
| Tooling | `install.sh` | Installs everything below that is **not** in this repo |

## Not in this repo (the installer fetches it)

| Thing | Source | How |
|---|---|---|
| `git curl unzip zsh kitty btop fastfetch cmatrix jetbrains-mono-fonts` | Fedora repos | `dnf install` |
| Oh My Zsh | [ohmyzsh/ohmyzsh](https://github.com/ohmyzsh/ohmyzsh) | `git clone` |
| Spicetify CLI (optional, `--spicetify`) | [spicetify/cli](https://github.com/spicetify/cli) | official install script, downloaded to a temp file and then run |

Breeze GTK / the `Breeze_Light` cursor come with KDE Plasma and are not installed separately.

## Install

```sh
curl -fsSLO https://raw.githubusercontent.com/Erni0k/dotFiles/main/install.sh
less install.sh          # read it first - it runs sudo and rewrites your Plasma config
bash install.sh          # add --system / --spicetify / --obsidian-vault DIR as needed
```

Options:

| Flag | Effect |
|---|---|
| `--system` | Installs the SDDM and Plymouth themes (`sudo`, writes `/etc/sddm.conf.d/tsukuyomi.conf`, rebuilds the initramfs). Asks for confirmation. |
| `--spicetify` | Installs Spicetify CLI and selects the `Tsukuyomi` theme. You still have to run `spicetify backup apply` yourself (see below). |
| `--obsidian-vault DIR` | Copies the Obsidian theme into `DIR/.obsidian`. |

What the script does, in order:

1. `dnf install` the packages above.
2. Clone Oh My Zsh.
3. Clone this repo as a bare repo to `~/.dotfiles` and check it out into `$HOME`.
   Files that would be overwritten are copied to `~/.dotfiles-backup/<timestamp>/` first.
4. Fix machine-specific values (see Caveats), place the Firefox files in your profile.
5. If run inside a Plasma session: stop `plasma-plasmashell` while files are written, restart it, apply the colour scheme and wallpaper.

Afterwards: log out and back in, run `chsh -s "$(command -v zsh)"`, restart Firefox, and pick the **Tsukuyomi** colour theme in VS Code.

### Spotify (Spicetify)

With `--spicetify` the CLI is installed and the theme selected. For Flatpak Spotify you must then make its
directory writable and apply (the script prints the exact commands):

```sh
sudo chmod a+wr -R <path printed by the script>
~/.spicetify/spicetify backup apply
```

## Caveats

- **Hardcoded home path.** The configs contain `/home/erni/...`. The installer rewrites it to your `$HOME`,
  so `git status` will show those files as modified. That is expected.
  Revert one with `dot checkout -- <file>` (alias below).
- **Wallpaper outside the repo.** `plasmarc` and `plasma-org.kde.plasma.desktop-appletsrc` point at a file in
  `~/Downloads` that is not part of this repo. The installer sets the bundled Tsukuyomi wallpaper instead.
  The lock screen preview also points at `~/Downloads` and will show no preview until you change it.
- **Firefox profile ID differs per machine.** The repo stores the files under the author's profile folder
  (`vajuw9ux.default-release`). Yours has a different random name. The installer reads `profiles.ini`,
  uses the default profile of the install, and copies the files there. If you have never started Firefox, or use
  several profiles, no files are installed - start Firefox once and run the script again, or copy
  `chrome/` and `user.js` by hand. An existing `user.js` is kept: only the block between
  `tsukuyomi-rice:start` and `tsukuyomi-rice:end` is replaced.
- **Plasma activity ID differs per machine.** Panels and widgets in `plasma-org.kde.plasma.desktop-appletsrc`
  are tied to an activity UUID. The installer swaps in your current activity ID via D-Bus. If that fails you get a warning;
  if panels are missing after login, replace the old UUID in that file with the one from
  `~/.config/kactivitymanagerdrc`.
- **This replaces your panel layout.** Panels, widgets, window and lock-screen settings are overwritten.
  `kwinrc` also contains tiling layout UUIDs and `kcminputrc` a touchpad entry for the author's laptop; both are harmless on
  other hardware but are not meant for it. Restore from `~/.dotfiles-backup/` if you do not like the result.
- **Plasma overwrites its config on logout.** Run the installer from a Plasma session (it stops the shell for you)
  or from a TTY, then log out and back in. Do not tweak settings between the install and the re-login.
- **System themes are opt-in.** `--system` copies files into `/usr/share`, adds a drop-in to `/etc/sddm.conf.d/`
  and runs `plymouth-set-default-theme -R tsukuyomi`, which rebuilds the initramfs. To undo it, remove
  `/etc/sddm.conf.d/tsukuyomi.conf` and run `sudo plymouth-set-default-theme -R bgrt`.
- **No VS Code `settings.json`.** Only the theme extension is tracked. Select it manually. If VS Code does not
  list it, the extension was dropped in by file copy rather than installed - restart VS Code first.
- **Fonts.** JetBrains Mono (kitty and the system monospace font) comes from Fedora. No Nerd Font is required by the configs.
- **Fedora only.** The installer calls `dnf`. On another distro install the packages by hand and run the checkout steps manually.

### Tested / not tested

The installer was run end to end in a throwaway `$HOME` (packages stubbed): checkout, backups, path rewrite, Firefox
relocation and a second run all behave as described above. **Not tested on a clean machine:** the Plasma-session path
(stopping/starting `plasma-plasmashell`, applying the colour scheme and wallpaper, re-binding the activity ID),
`--system`, `--spicetify` and `--obsidian-vault`.

## Managing the dotfiles

The repo is bare and lives in `~/.dotfiles`. Add this alias to your shell and use `dot` instead of `git`:

```sh
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot status
dot add ~/.config/kitty/kitty.conf
dot commit -m "Tweak kitty opacity"
dot push
```

`status.showUntrackedFiles` is set to `no`, so `$HOME` does not drown the output. Add files by name - never `dot add .`.
Do not add anything that holds secrets (`~/.ssh`, `~/.gnupg`, browser profiles, `*_history`, `~/.config/gh`).

## Credits

[Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh), [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono), [Spicetify](https://github.com/spicetify/cli).
