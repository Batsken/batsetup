#!/bin/bash
#
# Link the config files in dotfiles into the home directory. Needs no sudo.

# Directory this script is in
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)" || exit 1

# Remove links to files that are no longer in dotfiles
for link in "$HOME"/.[!.]* "$HOME"/.local/bin/*; do
    [[ -L $link && ! -e $link && $(readlink -m "$link") == "$dir"/dotfiles/* ]] && rm "$link"
done
if [[ -d $HOME/.config ]]; then
    while IFS= read -r -d '' link; do
        [[ $(readlink -m "$link") == "$dir"/dotfiles/* ]] && rm "$link"
    done < <(find "$HOME/.config" -xtype l -print0)
fi

# Keep existing config files as a backup, a real file would make stow stop
for file in .zshrc .config/bat/config .config/git/config; do
    if [[ -f $HOME/$file && ! -L $HOME/$file ]]; then
        mv --backup=numbered "$HOME/$file" "$HOME/$file.bak" || exit 1
    fi
done

# The same for the Neovim config, as a whole: an old init.vim next to init.lua is an error
config="$HOME/.config/nvim"
if [[ -d $config && ! -L $config && ! -L $config/init.lua ]]; then
    mv --backup=numbered -T "$config" "$config.bak" || exit 1
fi

# Link the config files. --no-folding keeps ~/.config a real directory, so other
# programs do not write their config into this repo.
stow --no-folding --dir="$dir" --target="$HOME" dotfiles || exit 1

# Settings of only this computer. Without this file, git config --global and other
# programs would write to the linked config, in this repo.
touch "$HOME/.gitconfig" || exit 1
