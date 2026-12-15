# Tsukuyomi

KDE Plasma 6 rice on Fedora: black, white and a single red (`#d71921`).

![desktop](screenshots/desktop.png)

| | |
|---|---|
| ![terminal](screenshots/terminal_btop.png) | ![dolphin](screenshots/dolphin.png) |
| kitty + fastfetch, btop | Dolphin |

![lockscreen](screenshots/lockscreen.png)

| | |
|---|---|
| OS | Fedora 43 |
| DE | KDE Plasma 6 |
| Terminal | kitty, zsh + Oh My Zsh |
| Font | JetBrains Mono |
| Colors / icons | `Tsukuyomi.colors` / Papirus-Dark with grey folders (`Tsukuyomi` variant) |
| Cursor / GTK | Breeze_Light / Breeze (dark) |
| Wallpapers | [`walls/`](walls), `Tsukuyomi` |
| Also themed | fastfetch, btop, Firefox (userChrome), Spicetify, VS Code, Obsidian, SDDM, Plymouth |

## Install

The repo is a bare git repo checked out into `$HOME`. `install.sh` installs the packages, Oh My Zsh and the dotfiles;
anything it replaces is copied to `~/.dotfiles-backup/` first.

```sh
curl -fsSLO https://raw.githubusercontent.com/Erni0k/dotFiles/main/install.sh
less install.sh   # it runs sudo and rewrites your Plasma config - read it
bash install.sh   # optional: --system (SDDM + Plymouth), --spicetify, --obsidian-vault DIR
```

**Heads up:**
- It overwrites your Plasma panels, widgets and lock screen. Log out and back in afterwards.
- The configs contain `/home/erni`; the script rewrites it to your `$HOME`, so `git status` shows those files as modified.
- Firefox profile ID and the Plasma activity UUID differ per machine; the script detects them. If panels are
  missing after login, the activity UUID in `.config/plasma-org.kde.plasma.desktop-appletsrc` is the first thing to check.
- Tested only in a throwaway `$HOME` with packages stubbed. Not tested on a clean machine: the Plasma-session steps,
  `--system`, `--spicetify`, `--obsidian-vault`.

## Manage

```sh
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot status && dot add <file> && dot commit -m "..." && dot push
```

Add files by name, never `dot add .`.
