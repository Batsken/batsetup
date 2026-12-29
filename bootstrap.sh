#!/bin/bash
#
# Run the setup.sh of every directory in this repo.
#
# Usage: ./bootstrap.sh            run all of them
#        ./bootstrap.sh console    run only the named ones

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)" || exit 1

if (( $# )); then
    names=("$@")
else
    names=()
    for script in "$repo"/*/setup.sh; do
        [[ -f $script ]] && names+=("$(basename "$(dirname "$script")")")
    done
fi

failed=()
for name in "${names[@]}"; do
    echo "==> $name"
    if ! (cd "$repo/$name" && bash ./setup.sh); then
        echo "==> $name failed" >&2
        failed+=("$name")
    fi
done

if (( ${#failed[@]} )); then
    echo "Failed: ${failed[*]}" >&2
    exit 1
fi
echo "All done"
