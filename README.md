# dotfile

**My Debian desktop: the settings, kept in a bare Git repository.**

![My desktop](.config/screenshot.webp)

Settings for xmonad and xmobar, dwm, kitty, alacritty, picom, neovim, vim and zsh. There are no symlinks: the files are really in the home folder, and Git still tracks them.

## Install

~~~bash
git clone --bare https://gitlab.com/niharokz/dotfile.git $HOME/.config/.dotfile
alias dot='/usr/bin/git --git-dir=$HOME/.config/.dotfile --work-tree=$HOME'
dot checkout
~~~

Git stops at `checkout` when a file of the same name is already in your home folder. Move that file away first, then run it again.

## Usage

The files are now in your home folder, and still under version control through the bare repository in `~/.config/.dotfile`.

To interact with the bare Git repository, you need the following alias:

~~~bash
alias dot='/usr/bin/git --git-dir=$HOME/.config/.dotfile --work-tree=$HOME'
~~~


Note: the [`.alias`](https://gitlab.com/niharokz/dotfile/-/blob/master/.config/.alias) file in the dotfiles repository already contains this alias, so you're good to go.

With the `dot` alias, you can now manage the dotfiles via the bare Git repository, just as you would with the `git` command:

Edited your dotfiles? No problem, commit and push the changes:

~~~bash
dot add ~/.vimrc
dot commit -m "Edit .vimrc"
dot push
~~~

Pushed changes to the remote repository from another machine? Easy, just pull down the new version:

~~~bash
dot pull
~~~

Want to know what's going on?

~~~bash
dot status
~~~

Don't want to see untracked files:

~~~bash
dot config status.showUntrackedFiles no
~~~

## References

Using a bare Git repository is described here:

- <https://developer.atlassian.com/blog/2016/02/best-way-to-store-dotfiles-git-bare-repo/>

## Licence

[MIT](LICENSE). dwm keeps its own licence, in `.config/dwm/LICENSE`.
