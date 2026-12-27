#!/bin/zsh

#
#       ███╗   ██╗██╗██╗  ██╗ █████╗ ██████╗ ███████╗
#       ████╗  ██║██║██║  ██║██╔══██╗██╔══██╗██╔════╝
#       ██╔██╗ ██║██║███████║███████║██████╔╝███████╗
#       ██║╚██╗██║██║██╔══██║██╔══██║██╔══██╗╚════██║
#       ██║ ╚████║██║██║  ██║██║  ██║██║  ██║███████║
#       ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
#       DRAFTED BY [https://nih.ar] ON 27-12-2026
#       SOURCE [prompt.zsh] LAST MODIFIED ON 27-12-2026
#
#       The prompt, in four looks. Change it at any time:  look full | two | one | box
#       full: user@host, the whole path, and a line of its own for Git: branch, commits to push (↑) and to
#       pull (↓), files staged (+), changed (~), new (?), in conflict (!), stashed (≡), and the last commit.
#       Only normal letters and signs, no special font: it looks the same on the phone.
#       What it shows: folder, git branch (● = changes not committed), how long a slow command
#       took, and a red number when the last command failed.
#       The text is built new each time, without prompt_subst: a strange branch name cannot run anything.
#

_look_file="$XDG_STATE_HOME/zsh/look"
[[ -n $PROMPT_LOOK ]] || PROMPT_LOOK=$(cat "$_look_file" 2>/dev/null)
look() {
  [[ $1 == (full|two|one|box) ]] || { echo "look full | two | one | box   (now: ${PROMPT_LOOK:-full})"; return $(( $# > 0 )); }
  PROMPT_LOOK=$1; print -r -- $1 > "$_look_file"
}
autoload -Uz vcs_info add-zsh-hook
zmodload zsh/datetime
[[ $COLORTERM == (truecolor|24bit) || $TERM == (*kitty*|*direct*) ]] || zmodload zsh/nearcolor 2>/dev/null   # 256 colours: take the nearest

typeset -A _pc=(teal '#66BDB3' deep '#3A807A' blue '#A9B8FF' gold '#E0A63A' red '#FF6B6B' text '#E6ECEC' dim '#7C8C8A' line '#46605D' bar '#17302E' ink '#0B1517')

# short names for the main folders: the prompt shows ~docker/caddy, and "cd ~docker/caddy" works
hash -d docker=$DATAR/docker work=$WORK data=$DATA

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr '●'
zstyle ':vcs_info:git:*' unstagedstr '●'
zstyle ':vcs_info:git:*' formats '%b' '%c%u'
zstyle ':vcs_info:git:*' actionformats '%b (%a)' '%c%u'

# what Git says about this folder, in _git: empty when it is no repository
_prompt_git() {
  _git=
  local out l branch= oid= up= ; local -i ahead=0 behind=0 staged=0 changed=0 fresh=0 clash=0 stash=0
  out=$(GIT_OPTIONAL_LOCKS=0 timeout 2 git status --porcelain=v2 --branch --show-stash 2>/dev/null) || return
  for l in "${(f)out}"; do
    case $l in
      '# branch.oid '*) oid=${l#\# branch.oid } ;;
      '# branch.head '*) branch=${l#\# branch.head } ;;
      '# branch.upstream '*) up=${l#\# branch.upstream } ;;
      '# branch.ab '*) ahead=${${l#*+}%% *}; behind=${l##*-} ;;
      '# stash '*) stash=${l#\# stash } ;;
      [12]' '*) [[ ${l[3]} == . ]] || (( staged++ )); [[ ${l[4]} == . ]] || (( changed++ )) ;;
      'u '*) (( clash++ )) ;;
      '? '*) (( fresh++ )) ;;
    esac
  done
  [[ $branch != '(detached)' ]] || branch="at ${oid[1,7]}"
  _git="$teal${branch//\%/%%}$e"
  local dir; dir=$(git rev-parse --git-dir 2>/dev/null)
  if [[ -d $dir/rebase-merge || -d $dir/rebase-apply ]]; then _git+=" ${red}rebase is open$e"
  elif [[ -e $dir/MERGE_HEAD ]]; then _git+=" ${red}merge is open$e"
  elif [[ -e $dir/CHERRY_PICK_HEAD || -e $dir/REVERT_HEAD ]]; then _git+=" ${red}pick is open$e"; fi
  if [[ -z $up ]]; then _git+="  ${dim}not on a server$e"
  elif (( ahead + behind == 0 )); then _git+="  ${dim}= ${up//\%/%%}$e"
  else
    (( ahead )) && _git+="  $blue↑$ahead to push$e"
    (( behind )) && _git+="  $blue↓$behind to pull$e"
  fi
  (( clash ))   && _git+="  $red!$clash conflict$e"
  (( staged ))  && _git+="  $teal+$staged staged$e"
  (( changed )) && _git+="  $gold~$changed changed$e"
  (( fresh ))   && _git+="  $gold?$fresh new$e"
  (( stash ))   && _git+="  $dim≡$stash stashed$e"
  (( clash + staged + changed + fresh )) || _git+="  $teal✓ clean$e"
  local last; last=$(git log -1 --format='%h  %cr  %s' 2>/dev/null)
  if [[ -n $last ]]; then
    local -i room=$(( COLUMNS - 6 )); (( ${#last} <= room )) || last="${last[1,room-1]}…"
    _last="$dim${last//\%/%%}$e"
  else _last=; fi
}

_prompt_start() { _pt=$EPOCHREALTIME; }
_prompt_info() {
  _code=$?                                                       # first: everything after it changes it
  _took=""
  if [[ -n $_pt ]]; then
    local -i s=$(( EPOCHREALTIME - _pt )); _pt=
    if (( s >= 3600 )); then _took="$(( s / 3600 ))h$(( s % 3600 / 60 ))m"
    elif (( s >= 60 )); then _took="$(( s / 60 ))m$(( s % 60 ))s"
    elif (( s >= 3 )); then _took="${s}s"; fi
  fi
  vcs_info
  _branch=${vcs_info_msg_0_//\%/%%} _dirty=${vcs_info_msg_1_:+●}
  local first=$'\n'; [[ -n $_prompt_seen ]] || first=; _prompt_seen=1    # an empty line between commands
  # colours as variables: a "}" inside ${…:+…} would end it too early
  local teal="%F{$_pc[teal]}" deep="%F{$_pc[deep]}" blue="%F{$_pc[blue]}" gold="%F{$_pc[gold]}" red="%F{$_pc[red]}"
  local text="%F{$_pc[text]}" dim="%F{$_pc[dim]}" line="%F{$_pc[line]}" ink="%F{$_pc[ink]}" e="%f"
  local where='%(6~|%-1~/…/%4~|%~)' who="$blue%m$e" sign="❯" ok=$teal git= bad= took= dot=
  (( EUID )) || { who="${red}root$e$dim@$e$who"; sign="#"; }
  [[ -z $_dirty ]] || dot=" $gold●$e"
  [[ -z $_took ]] || took="  $dim$_took$e"
  (( _code == 0 )) || { bad="  $red✗ $_code$e"; ok=$red; }
  case $PROMPT_LOOK in
    one)
      [[ -z $_branch ]] || git=" $teal$_branch$e$dot"
      PROMPT="$who %B$text%2~$e%b$git %B$ok$sign$e%b "
      RPROMPT="$bad$took" ;;
    box)
      [[ -z $_branch ]] || git="%K{$_pc[deep]}$ink $_branch${_dirty:+ ●} $e%k"
      PROMPT="$first%K{$_pc[blue]}$ink%B %m %b$e%k%K{$_pc[bar]}$text $where $e%k$git$bad$took"$'\n'"%B$ok$sign$e%b "
      RPROMPT= ;;
    two)
      [[ -z $_branch ]] || git="  ${deep}on $teal$_branch$e$dot"
      PROMPT="$first$line╭─$e $who %B$text$where$e%b$git$bad$took"$'\n'"$line╰─$e%B$ok$sign$e%b "
      RPROMPT="$line%D{%H:%M}$e" ;;
    *)
      # the terminal's own bright colours, like the old prompt: they work with any TERM
      teal='%B%F{green}' blue='%B%F{blue}' gold='%B%F{yellow}' red='%B%F{red}' dim='%b%F{cyan}' line='%B%F{red}' e='%f%b'
      ok=$teal; bad=; took=
      (( _code == 0 )) || { bad="  $red✗ $_code$e"; ok=$red; }
      [[ -z $_took ]] || took="  $dim$_took$e"
      _prompt_git
      [[ -z $VIRTUAL_ENV ]] || git="  ${gold}py:${${VIRTUAL_ENV:t}//\%/%%}$e"
      PROMPT="$first$line╭─[$e%(!.$red.$gold)%n$e$teal@$e$blue%M$e %B%F{magenta}%/$e$line]$e$git$bad$took%(1j.  $dim%j in the background$e.)"$'\n'
      [[ -z $_git ]] || PROMPT+="$line├─$e $_git"$'\n'
      [[ -z $_git || -z $_last ]] || PROMPT+="$line│$e  $_last"$'\n'
      PROMPT+="$line╰─$e$ok$sign$e "
      RPROMPT="$dim%D{%a %d %b  %H:%M}$e" ;;
  esac
}
add-zsh-hook preexec _prompt_start
precmd_functions=(_prompt_info ${precmd_functions:#_prompt_info})
