#!/bin/bash
#
# Install batsetup on a new computer: download the newest version and run bootstrap.sh.
#
# Run it as your normal user, see README.md.

url="https://github.com/Batsken/batsetup.git"
repo="$HOME/.batsetup"

die() {
    echo "$*" >&2
    exit 1
}

# In a function, so nothing runs when only a part of this file was downloaded
main() {
    local version

    (( EUID )) || die "Run this as your normal user, not as root."
    [[ ! -e $repo ]] || die "$repo exists already. Run $repo/bootstrap.sh to install it, or batsetup-update to update it."
    command -v sudo >/dev/null || die "sudo is missing. As root, run: apt install sudo && adduser $(id -un) sudo
Then log out and in, and run this again."
    sudo -v || die "$(id -un) can not use sudo. As root, run: adduser $(id -un) sudo
Then log out and in, and run this again."

    if ! command -v git >/dev/null; then
        sudo apt update
        sudo apt install -y git ca-certificates || exit 1
    fi

    git clone --quiet "$url" "$repo" || exit 1

    # Go to the newest version. Same choice as batsetup-update, which later moves master forward.
    version="$(git -C "$repo" tag --merged origin/master | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)"
    if [[ -n $version ]]; then
        git -C "$repo" reset --quiet --hard "$version" || exit 1
        echo "Installing batsetup $version"
    else
        echo "There is no released version yet, installing the latest master"
    fi

    bash "$repo/bootstrap.sh"
}

main
