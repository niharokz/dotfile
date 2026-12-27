#!/bin/zsh

#
#       ███╗   ██╗██╗██╗  ██╗ █████╗ ██████╗ ███████╗
#       ████╗  ██║██║██║  ██║██╔══██╗██╔══██╗██╔════╝
#       ██╔██╗ ██║██║███████║███████║██████╔╝███████╗
#       ██║╚██╗██║██║██╔══██║██╔══██║██╔══██╗╚════██║
#       ██║ ╚████║██║██║  ██║██║  ██║██║  ██║███████║
#       ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
#       DRAFTED BY [https://nih.ar] ON 11-05-2021
#       SOURCE [.zprofile] LAST MODIFIED ON 27-12-2026
#
#       Login shells only. The environment is in .zshenv.
#

# what programs put there for every login shell (zsh does not read it by itself)
for _f in /etc/profile.d/*.sh(N); do [[ -r $_f ]] && emulate sh -c 'source "$_f"'; done
unset _f

# ours in front again
path=("$HOME/.local/bin" "$CARGO_HOME/bin" "$GOPATH/bin" $path)

# after GNUPGHOME, so the agent serves the keyring in ~/.config/gnupg
(( $+commands[gpgconf] )) && gpgconf --launch gpg-agent
