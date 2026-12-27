#!/bin/zsh

#
#       ███╗   ██╗██╗██╗  ██╗ █████╗ ██████╗ ███████╗
#       ████╗  ██║██║██║  ██║██╔══██╗██╔══██╗██╔════╝
#       ██╔██╗ ██║██║███████║███████║██████╔╝███████╗
#       ██║╚██╗██║██║██╔══██║██╔══██║██╔══██╗╚════██║
#       ██║ ╚████║██║██║  ██║██║  ██║██║  ██║███████║
#       ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
#       DRAFTED BY [https://nih.ar] ON 30-09-2020
#       SOURCE [aliases.zsh] LAST MODIFIED ON 27-12-2026
#
#       Sourced by .zshrc, only for the prompt: scripts never see these.
#

### ────────────────────────────
### 🗑 rm moves things away, nothing is deleted

# "sudo " and "s" end with a space, so that "sudo rm" does the same
alias sudo='sudo '
alias rm="${(q)ZDOTDIR}/bin/rm-safe --to ${(q)REMOVED}"
alias rmdir="${(q)ZDOTDIR}/bin/rm-safe --to ${(q)REMOVED} --rmdir"
alias unrm="${(q)ZDOTDIR}/bin/rm-safe --to ${(q)REMOVED} --undo"          # unrm [name]
alias rml="${(q)ZDOTDIR}/bin/rm-safe --to ${(q)REMOVED} --list"           # what was removed
alias rmclean="${(q)ZDOTDIR}/bin/rm-safe --to ${(q)REMOVED} --clean"      # rmclean [days]: delete for good what is older, asks
alias cp='cp -i'
alias mv='mv -i'
alias mkdir='mkdir -p'

### ────────────────────────────
### 🔧 Shortcuts

alias c='clear'
alias f='fzf'
alias g='git'
alias s='sudo '
alias v='nvim'
alias vi='nvim'
alias rc='rclone'
alias home='cd ~'
alias ports='sudo ss -tulpn'
alias path='print -l $path'
alias please='sudo $(fc -ln -1)'
alias grep='grep --color=auto'

if (( $+commands[eza] )); then _ls=eza; elif (( $+commands[exa] )); then _ls=exa; else _ls=; fi
if [[ -n $_ls ]]; then
  alias ls="$_ls" ll="$_ls -l" lt="$_ls -T" la="$_ls -la" l="$_ls -la --sort=date --reverse"
else
  alias ls='ls --color=auto' ll='ls -lh' la='ls -lAh' l='ls -lAht'
fi
unset _ls

if (( $+commands[batcat] )); then
  alias bat='batcat' z='nvim $(fzf -m --preview="batcat --color=always {}" --select-1 --exit-0)'
else
  alias z='nvim $(fzf -m --preview="cat {}" --select-1 --exit-0)'
fi
(( $+commands[vnstat] )) && alias vn="vnstat -m | awk -v m=\$(date +%Y-%m) '\$1==m {print \$8, \$9}'"

# every text file below this folder, one after the other
catall() { local f; for f in **/*(.N); do print -r -- "===== $f ====="; if file -b --mime "$f" | command grep -q text; then cat -- "$f"; else print '[not text]'; fi; print; done; }

### ────────────────────────────
### 📁 Places

alias data='cd $DATA' ddata='cd $DATA'
alias note='cd $DATA/notes'
alias share='cd $DATA/share'
alias b='cd $BACKUP'
alias w='cd $WORK' work='cd $WORK'
alias apps='cd $WORK/apps'
alias narch='cd $WORK/narch'
alias nhr='cd $WORK/nih.ar'
alias dod='cd $DATAR/docker'
alias ..='cd ..' ...='cd ../..' ....='cd ../../..'

### ────────────────────────────
### 🐳 Docker

alias d='docker'
alias dc='docker compose'
alias dps='dc ps'
alias dlogs='dc logs -f'
alias dprune='docker system prune -f'
dr()  { docker compose down && docker compose up -d; }
dbr() { docker compose down && docker compose build --no-cache && docker compose up -d; }
dls() { docker ps -a --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'; }
# da: all apps and their containers · da <app>: its containers · da <app> logs -f: any compose command, from any folder
da() {
  local app=$1 base=$DATAR/docker
  if [[ -z $app ]]; then
    { print 'APP|CONTAINER|STATE'; docker ps -a --format '{{.Label "com.docker.compose.project"}}|{{.Names}}|{{.Status}}' | sed 's/^|/-|/' | sort; } | awk -F'|' '{ printf "%-16s %-26s %s\n", $1, $2, $3 }'
  elif [[ $app != */* && -d $base/$app ]]; then shift; (cd -q "$base/$app" && docker compose "${@:-ps}")
  else print -u2 "no app $app in $base"; return 1; fi
}
_da() { (( CURRENT == 2 )) && _files -W "$DATAR/docker" -/; }
(( $+functions[compdef] )) && compdef _da da
alias dok='/usr/bin/git --git-dir=$XDG_CONFIG_HOME/.dok --work-tree=$DATAR/docker'     # git for the Docker settings, like "dot"

### ────────────────────────────
### 🧩 My apps

alias kronos='docker exec kronos kronos' k='docker exec kronos kronos' kl='docker exec kronos kronos list' kr='docker exec kronos kronos run'
alias nimo='docker exec -it omnimo /app/omnimo ask'
alias x='docker exec -i omnimo /app/omnimo notify'

### ────────────────────────────
### 🧬 Dotfiles (bare repository) and narch

alias dot='/usr/bin/git --git-dir=$XDG_CONFIG_HOME/.dotfile --work-tree=$HOME'
alias pywork='source "$WORK/pyenv/bin/activate"'
alias dwd='$WORK/narch/downloader.py'
alias h='$WORK/narch/headerize.py'
vih() {   # opens a file with the header; a new or empty one gets it first. Each save in nvim sets the date
  [[ $# == 1 ]] || { print -u2 'vih <file>'; return 1; }
  [[ -e $1 ]] || : > "$1" || return
  command grep -qs 'LAST MODIFIED ON' "$1" || "$WORK/narch/headerize.py" "$1"
  nvim "$1"
}
alias nf='$WORK/narch/niharfetch.sh'
[[ -x $WORK/narch/notify.sh ]] && alias n='$WORK/narch/notify.sh'
alias rmv='safe_move'
alias ex='extract_archive'
alias t='create_backup'
alias tg='create_backup_gpg'
alias xt='extract_tar'           # was "tr", which hid the real tr
alias edit-alias='$EDITOR $ZDOTDIR/aliases.zsh'
alias reload-alias='source $ZDOTDIR/aliases.zsh'

### ────────────────────────────
### 📦 Packages (Debian)

alias apt='sudo apt'
alias nay='sudo apt remove --purge'
alias update='sudo apt update && sudo apt upgrade && sudo apt autoremove'
