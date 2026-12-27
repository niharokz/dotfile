#!/bin/zsh

#
#       ███╗   ██╗██╗██╗  ██╗ █████╗ ██████╗ ███████╗
#       ████╗  ██║██║██║  ██║██╔══██╗██╔══██╗██╔════╝
#       ██╔██╗ ██║██║███████║███████║██████╔╝███████╗
#       ██║╚██╗██║██║██╔══██║██╔══██║██╔══██╗╚════██║
#       ██║ ╚████║██║██║  ██║██║  ██║██║  ██║███████║
#       ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
#       DRAFTED BY [https://nih.ar] ON 30-10-2020
#       SOURCE [.zshrc] LAST MODIFIED ON 27-12-2026
#
#       Interactive shell only. Environment: .zshenv · prompt: prompt.zsh · shortcuts: aliases.zsh
#

[[ -o interactive ]] || return

### ────────────────────────────
### 🧠 Options

setopt autocd                    # type a folder name to go there
setopt interactive_comments      # allow # comments at the prompt
setopt no_beep
stty stop undef 2>/dev/null      # free Ctrl+S
[[ $TERM == xterm-kitty ]] && ! infocmp xterm-kitty &>/dev/null && export TERM=xterm-256color
[[ $TERM == xterm ]] && infocmp xterm-256color &>/dev/null && export TERM=xterm-256color   # MobaXterm says "xterm" (8 colours) but shows all
export GPG_TTY="$TTY"            # the question for the key's password needs this terminal

### ────────────────────────────
### 🔐 Secrets as variables (never in git)

for _f in "$SECRETS/env" "$SECRETS"; do [[ -f $_f ]] && { source "$_f"; break; }; done
unset _f

### ────────────────────────────
### 🗂 History

HISTFILE="$XDG_STATE_HOME/zsh/history"
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"
HISTSIZE=50000
SAVEHIST=50000
setopt share_history             # all open shells see each other's commands
setopt hist_ignore_all_dups      # keep only the newest copy of a command
setopt hist_ignore_space         # " cmd" is not saved (handy for secrets)
setopt hist_reduce_blanks
setopt extended_history          # with the time

### ────────────────────────────
### 🔍 Completion (its files are in ~/.cache)

autoload -Uz compinit
zmodload zsh/complist
[[ -d $XDG_CACHE_HOME/zsh ]] || mkdir -p "$XDG_CACHE_HOME/zsh"
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
_comp_options+=(globdots)
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/zcompcache"
eval "$(dircolors -b)"
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

### ────────────────────────────
### ⌨️ Vim keys

bindkey -v
export KEYTIMEOUT=1
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char
bindkey '^?' backward-delete-char
bindkey '^[[P' delete-char
bindkey '^[[3~' delete-char

# block cursor in normal mode, a line in insert mode
zle-keymap-select() { [[ $KEYMAP == vicmd ]] && echo -ne '\e[1 q' || echo -ne '\e[5 q'; }
zle -N zle-keymap-select
zle-line-init() { zle -K viins; echo -ne '\e[5 q'; }
zle -N zle-line-init

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^e' edit-command-line   # edit this line in nvim

### ────────────────────────────
### 📁 Tools

# lf that stays in the last folder you were in
lfcd() {
  local tmp dir
  tmp="$(mktemp)"
  lf -last-dir-path="$tmp" "$@"
  if [[ -f $tmp ]]; then
    dir="$(<"$tmp")"; command rm -f "$tmp"
    [[ -d $dir ]] && cd "$dir"
  fi
}
bindkey -s '^o' 'lfcd\n'
bindkey -s '^a' 'bc -lq\n'
bindkey -s '^f' 'cd "$(dirname "$(fzf)")"\n'

### ────────────────────────────
### 🧩 Prompt, functions, shortcuts (functions first, so that no alias gets into them)

source "$ZDOTDIR/prompt.zsh"
[[ -f $WORK/narch/shellfunctions.sh ]] && source "$WORK/narch/shellfunctions.sh"
source "$ZDOTDIR/aliases.zsh"

### ────────────────────────────
### 🔌 Plugins (Debian and Arch keep them in different places)

_plugin() {
  local d
  for d in /usr/share/zsh/plugins/$1 /usr/share/$1 $XDG_DATA_HOME/zsh/plugins/$1; do
    [[ -r $d/$2 ]] && { source "$d/$2"; return 0; }
  done
  return 1
}
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#5C6B6A'
_plugin zsh-autosuggestions zsh-autosuggestions.zsh
_plugin zsh-you-should-use you-should-use.plugin.zsh
_plugin zsh-history-substring-search zsh-history-substring-search.zsh \
  && { bindkey -M vicmd 'k' history-substring-search-up; bindkey -M vicmd 'j' history-substring-search-down; }
_plugin zsh-syntax-highlighting zsh-syntax-highlighting.zsh       # must be the last one
unfunction _plugin

### ────────────────────────────
### ⚡ Greeting: once per login, not in each shell inside a shell

[[ -o login && -x $WORK/narch/niharfetch.sh ]] && "$WORK/narch/niharfetch.sh"
true
