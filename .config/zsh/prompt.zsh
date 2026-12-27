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
#       The prompt, in three looks. Change it at any time:  look one | two | box
#       Only normal letters and signs, no special font: it looks the same on the phone.
#       What it shows: folder, git branch (● = changes not committed), how long a slow command
#       took, and a red number when the last command failed.
#       The text is built new each time, without prompt_subst: a strange branch name cannot run anything.
#

_look_file="$XDG_STATE_HOME/zsh/look"
[[ -n $PROMPT_LOOK ]] || PROMPT_LOOK=$(cat "$_look_file" 2>/dev/null)
look() {
  [[ $1 == (one|two|box) ]] || { echo "look one | two | box   (now: ${PROMPT_LOOK:-two})"; return $(( $# > 0 )); }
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
    *)
      [[ -z $_branch ]] || git="  ${deep}on $teal$_branch$e$dot"
      PROMPT="$first$line╭─$e $who %B$text$where$e%b$git$bad$took"$'\n'"$line╰─$e%B$ok$sign$e%b "
      RPROMPT="$line%D{%H:%M}$e" ;;
  esac
}
add-zsh-hook preexec _prompt_start
precmd_functions=(_prompt_info ${precmd_functions:#_prompt_info})
