#!/bin/zsh

#
#       ███╗   ██╗██╗██╗  ██╗ █████╗ ██████╗ ███████╗
#       ████╗  ██║██║██║  ██║██╔══██╗██╔══██╗██╔════╝
#       ██╔██╗ ██║██║███████║███████║██████╔╝███████╗
#       ██║╚██╗██║██║██╔══██║██╔══██║██╔══██╗╚════██║
#       ██║ ╚████║██║██║  ██║██║  ██║██║  ██║███████║
#       ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
#       DRAFTED BY [https://nih.ar] ON 27-12-2026
#       SOURCE [.zshenv] LAST MODIFIED ON 27-12-2026
#
#       Environment, for every zsh: login, script, "ssh nimory <command>".
#       /etc/zsh/zshenv sets ZDOTDIR to ~/.config/zsh. No secrets here: this file is public.
#

### ────────────────────────────
### 🗂 XDG base directories (first: everything below builds on these)

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
# XDG_RUNTIME_DIR is set by systemd-logind (/run/user/<uid>)

### ────────────────────────────
### 📁 Places

export DATAR="/home/datar"
export DATA="$DATAR/data"
export WORK="$DATA/workspace"
export NOTES="$DATA/notes"
export BACKUP="$DATA/backups"
export REMOVED="$BACKUP/removed"                                 # what "rm" moves away
export KEYS_HOME="$XDG_DATA_HOME/keys"                           # app signing keystores, one folder per app

export XDG_DESKTOP_DIR="$DATA"
export XDG_DOWNLOAD_DIR="$DATA/download"
export XDG_DOCUMENTS_DIR="$DATA/documents"
export XDG_MUSIC_DIR="$DATA/music"
export XDG_PICTURES_DIR="$DATA/photos"
export XDG_VIDEOS_DIR="$DATA/videos"

### ────────────────────────────
### 🧠 Core programs

export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"
export LESS="-FRX"                                               # colours; short texts do not open a pager

### ────────────────────────────
### 🔐 Secrets: one private place, ~/.config/.secrets (never in git)

export SECRETS="$XDG_CONFIG_HOME/.secrets"
[[ -f $SECRETS/rclone.conf ]] && export RCLONE_CONFIG="$SECRETS/rclone.conf"
for _c in "$SECRETS/cloudflared/cert.pem" "$XDG_CONFIG_HOME/cloudflared/cert.pem"; do
  [[ -r $_c ]] && { export TUNNEL_ORIGIN_CERT="$_c"; break; }    # cloudflared only looks in ~/.cloudflared
done
unset _c

### ────────────────────────────
### 🧹 Keep $HOME clean (tools that would otherwise write there)

export GNUPGHOME="$XDG_CONFIG_HOME/gnupg"                        # instead of ~/.gnupg
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"                   # instead of ~/.docker
export WGETRC="$XDG_CONFIG_HOME/wgetrc"                          # sets hsts-file, instead of ~/.wget-hsts
export LESSHISTFILE="-"                                          # no ~/.lesshst
export W3M_DIR="$XDG_STATE_HOME/w3m"                             # instead of ~/.w3m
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
export PYTHONSTARTUP="$XDG_CONFIG_HOME/python/startup.py"        # Debian 12: Python 3.11 needs this for its history
export PYTHON_HISTORY="$XDG_STATE_HOME/python_history"           # from Python 3.13
export SQLITE_HISTORY="$XDG_STATE_HOME/sqlite_history"

### ────────────────────────────
### 🛣 PATH (no duplicates)

typeset -U path
path=("$HOME/.local/bin" "$CARGO_HOME/bin" "$GOPATH/bin" $path)
export PATH
