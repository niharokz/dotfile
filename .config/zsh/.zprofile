#!/bin/zsh

#
#       ███╗   ██╗██╗██╗  ██╗ █████╗ ██████╗ ███████╗
#       ████╗  ██║██║██║  ██║██╔══██╗██╔══██╗██╔════╝
#       ██╔██╗ ██║██║███████║███████║██████╔╝███████╗
#       ██║╚██╗██║██║██╔══██║██╔══██║██╔══██╗╚════██║
#       ██║ ╚████║██║██║  ██║██║  ██║██║  ██║███████║
#       ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
#       DRAFTED BY [https://nih.ar] ON 11-05-2021
#       SOURCE [.zprofile] LAST MODIFIED ON 21-11-2026
#
#       nimory login shell: environment only.
#       Lives in $ZDOTDIR (~/.config/zsh); /etc/zsh/zshenv sets ZDOTDIR so ~ stays clean.
#

### ────────────────────────────
### 🗂 XDG base directories (first: everything below builds on these)

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
# XDG_RUNTIME_DIR is set by systemd-logind (/run/user/<uid>)

### ────────────────────────────
### 🧠 Core programs

export EDITOR="nvim"
export TERMINAL="xterm"

### ────────────────────────────
### 📁 Base paths

export DATAR="/home/datar"
export DATA="$DATAR/data"
export WORK="$DATA/workspace"
export NOTES="$DATA/notes"
export BACKUP="$DATA/backups"
# app signing keystores, one folder per app
export KEYS_HOME="$XDG_DATA_HOME/keys"

### ────────────────────────────
### 📁 User directories (XDG)

export XDG_DESKTOP_DIR="$DATA"
export XDG_DOWNLOAD_DIR="$DATA/download"
export XDG_DOCUMENTS_DIR="$DATA/documents"
export XDG_MUSIC_DIR="$DATA/musics"
export XDG_PICTURES_DIR="$DATA/photos"
export XDG_VIDEOS_DIR="$DATA/videos"

### ────────────────────────────
### 🧹 Keep $HOME clean (tools that would otherwise write dotfiles there)

export HISTFILE="$XDG_DATA_HOME/zsh/history"                    # same path .zshrc uses
export LESSHISTFILE="-"                                          # no ~/.lesshst
export GNUPGHOME="$XDG_CONFIG_HOME/gnupg"                        # instead of ~/.gnupg
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"                   # instead of ~/.docker
export W3M_DIR="$XDG_STATE_HOME/w3m"                             # instead of ~/.w3m
export WGETRC="$XDG_CONFIG_HOME/wgetrc"                          # sets hsts-file, instead of ~/.wget-hsts
export CARGO_HOME="$XDG_DATA_HOME/cargo"                         # instead of ~/.cargo
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"                       # instead of ~/.rustup
export GOPATH="$XDG_DATA_HOME/go"                                # instead of ~/go
export GOMODCACHE="$XDG_CACHE_HOME/go/mod"
export GOCACHE="$XDG_CACHE_HOME/go/build"
export GOENV="$XDG_CONFIG_HOME/go/env"
export GOBIN="$HOME/.local/bin"
export npm_config_prefix="$HOME/.local"                          # global npm installs go to ~/.local/bin
export NPM_CONFIG_CACHE="$XDG_CACHE_HOME/npm"                    # instead of ~/.npm
export NODE_REPL_HISTORY="$XDG_STATE_HOME/node_repl_history"
export PYTHON_HISTORY="$XDG_STATE_HOME/python_history"           # Python 3.13+
export SQLITE_HISTORY="$XDG_STATE_HOME/sqlite_history"
export _JAVA_OPTIONS="-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"

# cloudflared CLI only looks in ~/.cloudflared; point it at the moved login cert
if [[ -r $XDG_CONFIG_HOME/cloudflared/cert.pem ]]; then
  export TUNNEL_ORIGIN_CERT="$XDG_CONFIG_HOME/cloudflared/cert.pem"
fi

### ────────────────────────────
### 🪟 X (only used if X is ever started on this box)

export XMONAD_CONFIG_HOME="$XDG_CONFIG_HOME/xmonad"
export XMONAD_DATA_HOME="$XDG_DATA_HOME/xmonad"
export XMONAD_CACHE_HOME="$XDG_CACHE_HOME/xmonad"
export XAUTHORITY="$XDG_RUNTIME_DIR/Xauthority"
export XINITRC="$XDG_CONFIG_HOME/X11/xinitrc"
export XSERVERRC="$XDG_CONFIG_HOME/X11/xserverrc"

### ────────────────────────────
### 🔐 GPG (after GNUPGHOME, so the agent serves the XDG keyring)

export GPG_TTY="$(tty)"
gpgconf --launch gpg-agent

### ────────────────────────────
### 🛣 PATH (no duplicates)

typeset -U path
path=("$HOME/.local/bin" "$CARGO_HOME/bin" "$GOPATH/bin" $path)
export PATH
