#!/bin/bash

# Neovim release to install. To update: change the version and both checksums, they are
# listed on https://github.com/neovim/neovim/releases
nvim_version=v0.13.0
nvim_sha256_x86_64=c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0
nvim_sha256_arm64=2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8

# Directory this script is in
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)" || exit 1

# starship is packaged from Debian 13 and Ubuntu 25.04 on
sudo apt update
sudo apt install -y git gh stow curl ca-certificates zsh starship zsh-autosuggestions zsh-syntax-highlighting eza bat fzf ripgrep zoxide htop tmux || exit 1

# Link the config files
bash "$dir/link.sh" || exit 1

# Change the shell to zsh
sudo chsh -s "$(which zsh)" "$(id -un)"

# Install Neovim in /opt/nvim, unless this version is there already. As the last step, the
# rest also works without it.
if [[ $(/opt/nvim/bin/nvim --version 2>/dev/null | head -n 1) != "NVIM $nvim_version" ]]; then
    case $(uname -m) in
        x86_64)        arch=x86_64 sha256=$nvim_sha256_x86_64 ;;
        aarch64|arm64) arch=arm64  sha256=$nvim_sha256_arm64 ;;
        *) echo "No Neovim release for $(uname -m)" >&2; exit 1 ;;
    esac
    tmp="$(mktemp -d)" || exit 1
    trap 'rm -rf "$tmp"' EXIT
    curl -fL -o "$tmp/nvim.tar.gz" \
        "https://github.com/neovim/neovim/releases/download/$nvim_version/nvim-linux-$arch.tar.gz" || exit 1
    echo "$sha256  $tmp/nvim.tar.gz" | sha256sum --check || exit 1
    mkdir "$tmp/nvim" || exit 1
    tar -xzf "$tmp/nvim.tar.gz" -C "$tmp/nvim" --strip-components=1 || exit 1
    sudo rm -rf /opt/nvim || exit 1
    sudo cp -r "$tmp/nvim" /opt/nvim || exit 1
fi
sudo ln -sfn /opt/nvim/bin/nvim /usr/local/bin/nvim || exit 1
