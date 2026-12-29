# batsetup
A full console setup: zsh with a prompt, tmux, git, Neovim and a set of command line
tools, installed and configured together. Everything uses the
[Nord](https://www.nordtheme.com) colors.

## Install
As your normal user, not as root:

```bash
sudo apt install curl
bash <(curl -fsSL https://raw.githubusercontent.com/Batsken/batsetup/master/install.sh)
```

This downloads the newest [version](#release-a-version) to `~/.batsetup` and runs `bootstrap.sh`.
If `bootstrap.sh` fails, run `~/.batsetup/bootstrap.sh` again.

To change things, fork the repo first and replace the address in `install.sh` and in the
command above.

`bootstrap.sh` runs `console/setup.sh`, which installs the packages with apt (Debian 13, Ubuntu 25.04 or newer), links
the files in `console/dotfiles` into the home directory, makes zsh the login shell and
installs [Neovim](#neovim) from its GitHub release.

- An existing `~/.zshrc`, `~/.config/bat/config` or `~/.config/git/config` is kept, with
  `.bak` added to its name. The same goes for the directory `~/.config/nvim`.
- An existing `~/.gitconfig` stays in use, its settings win over the ones in this repo.
- Any other existing config file makes stow stop: move it away and run it again.

After the install:

1. Set a [Nerd Font](https://www.nerdfonts.com) in the terminal, the prompt and icons need it.
   For a server, install the font on the computer you connect from, not on the server.
2. Set your name and email for git:

   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```
3. Run `gh auth login` to use GitHub over HTTPS.
4. Log out and in again.

The files in the home directory are links, so editing `~/.zshrc` edits the file in
this repo.

| Tool | Used for | Config in `console/dotfiles` |
|---|---|---|
| [zsh](#zsh) | shell | `.zshrc`, `.config/dircolors` |
| [starship](#starship) | prompt | `.config/starship.toml`, `.config/starship-plain.toml` |
| [tmux](#tmux) | windows and panes, sessions that keep running | `.tmux.conf`, `.config/tmux/theme.conf` |
| [eza](#eza) | list files | `.config/eza/theme.yml` |
| [bat](#bat) | show files with syntax highlighting | `.config/bat/config` |
| [zoxide](#zoxide) | jump to directories | `.zshrc` |
| [fzf](#fzf) | fuzzy finder | `.config/fzf/fzf.zsh` |
| [ripgrep](#ripgrep) | search in files | |
| [htop](#htop) | process viewer | `.config/htop/htoprc` |
| [git](#git) | version control | `.config/git/config`, aliases in `.zshrc` |
| [gh](#gh) | GitHub | |
| [stow](#stow) | links the config files | |
| [Neovim](#neovim) | editor | `.config/nvim/init.lua` |

## Updates
Opening a terminal checks for a new version in the background, at most once a day. When there
is one, the next new terminal shows what changed and asks to update. After a no it asks again
a day later.

```bash
batsetup-update         # check now, and ask to update
```

- **What it does:** move `master` to the new version and link the config files again. Only when
  `console/setup.sh` changed it runs that too, which asks for the sudo password.
- **It does not update** when there are uncommitted changes, when `master` has commits that are
  not in the new version, or when something else than `master` is checked out. It shows which.
- **No updates, and no message?** A failed check is silent. Run `batsetup-update` to see the error.
- In a container there are no automatic checks.

### Release a version
Only tags like `v1.2.3` on `master` count, the message is shown when updating:

```bash
git switch master
git tag -a v1.1.0 -m "Add a theme for bat"
git push --follow-tags
```

Every computer offers to install a new version, so protect the GitHub account with two-factor
login, and `master` and the tags `v*` with a ruleset under **Settings > Rules**.

To push with SSH and still check for updates without a passphrase, change only the push address:

```bash
git remote set-url --push origin git@github.com:Batsken/batsetup.git
```

To undo a bad version, `git revert` it and release a new one. For one computer,
`git checkout v1.0.0` and then `console/link.sh` goes back right away. It gets no updates until
`git switch master`.

## zsh
Run `exec zsh` to load a changed `.zshrc`.

| Key | Action |
|---|---|
| `Tab`, `Shift-Tab` | complete, and move through the menu |
| `Up`, `Down` | search the history for commands starting with what is typed |
| `Ctrl-R` | search the history with [fzf](#fzf) |
| `Ctrl-T` | insert a file name, chosen with fzf |
| `Alt-C` | go to a directory below this one, chosen with fzf |
| `Ctrl-Left`, `Ctrl-Right` | move one word |
| `Ctrl-Delete` | delete the next word |
| `Ctrl-X Ctrl-E` | edit the command in `$EDITOR` |

- **History** is shared between open shells. Start a command with a space to keep it
  out of the history.
- **`...` and `....`** stand for `../..` and `../../..`: `cd ...`, `ls ....`
- **`md a/b/c`** creates a directory with its parents.

Two plugins are loaded:

- **zsh-autosuggestions** shows a suggestion from the history in gray. `Right` or
  `End` accepts all of it, `Ctrl-Right` one word.
- **zsh-syntax-highlighting** colors the command while typing. An unknown command is red.

## starship
The [starship](https://starship.rs) prompt. There is nothing to run.

- **Left:** directory, git branch and status, Docker context and Kubernetes.
- **Right:** duration of the last command, user, host, time and battery. Hidden
  inside tmux, which shows most of it in its status bar.
- Once a command is entered, its prompt shrinks to only the arrow.

- On the text console of the machine itself (`/dev/tty1` to `/dev/tty6`, not over SSH)
  a Nerd Font is not possible. There the prompt is plain text, from
  `.config/starship-plain.toml`, and `eza` shows no icons.
  The tmux status bar leaves its icons out there too. A shell inside tmux checks this
  when it starts: run `exec zsh` after attaching the session from another terminal.

`starship explain` describes what the current prompt shows.

## tmux
```bash
tmux new -s work        # start a session named work
tmux ls                 # list the sessions
tmux attach -t work     # go back to it
```

Press the prefix `Ctrl-B`, release it, then press:

| Key | Action |
|---|---|
| <code>&#124;</code> | split left and right (replaces `%`) |
| `-` | split top and bottom (replaces `"`) |
| arrow | go to another pane |
| `z` | zoom the pane, again to undo |
| `x` | close the pane |
| `c` | new window |
| `1` to `9` | go to that window, numbering starts at 1 |
| `,` | rename the window |
| `d` | detach, the session keeps running |
| `[` | scroll back, `q` to leave |
| `r` | reload `.tmux.conf` |
| `I` | install the plugins listed in `.tmux.conf` |

The session name in the status bar turns yellow while the prefix is active. The mouse
works too: click a pane or window, drag a border, scroll. Hold `Shift` to select text
with the terminal instead of tmux.

The first start downloads the plugin manager
[tpm](https://github.com/tmux-plugins/tpm) and the plugins from GitHub.

## eza
A replacement for `ls`, with colors and icons.

| Alias | Shows |
|---|---|
| `ls` | names only |
| `ll` | details with owner and group, with hidden files, directories first |
| `lld` | as `ll`, only directories and links to them |
| `llf` | as `ll`, only files and links to them |
| `llg` | as `ll`, with the git status of each file, without the `.git` directory |
| `llgd` | as `llg`, only directories |
| `llgf` | as `llg`, only files |

Options can be added: `ll -s modified` sorts by date, `ls -T -L 2` shows a tree of two
levels. Use `\ls` for the original `ls`.

## bat
Shows files like `cat`, with syntax highlighting, line numbers and git changes. Debian
and Ubuntu call the command `batcat`, `bat` is an alias for it.

```bash
bat setup.sh            # show a file, long files open in the pager, q to quit
bat -r 10:20 setup.sh   # only lines 10 to 20
bat -p setup.sh         # plain, without line numbers and frame
bat -A setup.sh         # show tabs, spaces and line ends
git diff | bat -l diff  # set the language for piped text
```

Use `batcat` in scripts, aliases do not work there.

## zoxide
`cd` is an alias for zoxide's `z`. It works like the normal `cd`, and also jumps to
directories visited before.

```bash
cd ~/projects/batsetup  # a normal path
cd setup                # jump to the most used directory matching "setup"
cd proj set             # match on more than one word
cd -                    # previous directory
zi setup                # choose from the matches with fzf
```

## fzf
Filters a list while typing. `Enter` selects, `Esc` cancels, `Tab` marks more than one
with `fzf -m`.

```bash
fzf                     # find a file below this directory
less "$(fzf)"           # open the chosen file
gco "$(git branch --format='%(refname:short)' | fzf)"   # switch branch
```

Files come from ripgrep: hidden files are included, files in `.gitignore` are not.

In the shell, fzf also opens with `Ctrl-R`, `Ctrl-T` and `Alt-C`, see [zsh](#zsh). `Ctrl-R` puts the
chosen command on the prompt, `Enter` then runs it.

## ripgrep
Searches in files, the command is `rg`. It skips hidden files and files in `.gitignore`.

```bash
rg TODO                 # search below this directory
rg -i todo src          # ignore case, only in src
rg -t py import         # only Python files
rg -l TODO              # only the file names
rg -C 3 TODO            # with 3 lines around each match
rg --hidden TODO        # hidden files too
```

`grep` is still the normal grep, with colors.

## htop
Start it with `htop`.

| Key | Action |
|---|---|
| `F3` or `/` | search |
| `F4` or `\` | filter |
| `F5` or `t` | tree view |
| `F6` or `>` | choose the sort column |
| `P`, `M` | sort by CPU, by memory |
| `u` | processes of one user |
| `F9` or `k` | send a signal to the process |
| `F2` | settings |
| `q` | quit |

Settings are saved in `htoprc` on quit, so they show up as changes in this repo.

## git
`g` is `git`. The most used zsh aliases:

| Alias | Command |
|---|---|
| `gst`, `gss` | `git status`, short |
| `ga`, `gaa` | `git add`, `--all` |
| `gd`, `gds` | `git diff`, `--staged` |
| `gc`, `gc!` | `git commit --verbose`, `--amend` |
| `gcmsg "text"` | `git commit --message` |
| `gb`, `gba` | `git branch`, `--all` |
| `gsw`, `gswc` | `git switch`, `--create` |
| `gco`, `gcb` | `git checkout`, `-b` |
| `gf`, `gl`, `gp` | `git fetch`, `pull`, `push` |
| `gm`, `grb` | `git merge`, `rebase` |
| `grs` | `git restore` |
| `gstp` | `git stash pop` |
| `glog`, `gloga` | log as a graph, of all branches |

The config has two files:

- `~/.config/git/config` is linked to this repo and the same on every computer.
- `~/.gitconfig` is only for this computer and wins. It has your name and email. `git config --global` and programs like
  VS Code write to it.

The shared config adds aliases that work after `git` or `g`:

| Alias | Command |
|---|---|
| `g st`, `g ci`, `g co` | `status`, `commit`, `checkout` |
| `g lg`, `g llg` | log as a graph with author and age, of all branches |
| `g df` | `difftool`, shows the changes in Neovim |

`gl` rebases local commits instead of merging. `gp` stops if a submodule has commits
that are not pushed yet.

## gh
GitHub from the console. Git uses its login for `https://github.com`.

```bash
gh auth login           # once per machine
gh repo clone owner/repo
gh pr create            # pull request for this branch
gh pr list
gh pr checkout 12
gh issue list
```

## stow
Links everything in `console/dotfiles` to the same path in the home directory. After adding a
file, run this from the root of the repo:

```bash
stow --no-folding --dir=console --target="$HOME" dotfiles
```

Add `-n -v` to only show what would change, or `-D` to remove the links.

## Neovim
The editor: `nvim`, or `vi` and `vim`. It is also `$EDITOR`, so git uses it for commit
messages. The first start downloads the plugins from GitHub.

```bash
nvim setup.sh           # open a file
nvim .                  # open a directory with the file tree
```

The leader key is `Space`:

| Key | Action |
|---|---|
| `Ctrl-N` | show or hide the file tree, `g?` in the tree lists its keys |
| `Space e` | show the current file in the tree |
| `Ctrl-P` | find a file |
| `Space /` | search text in the project |
| `Shift-H`, `Shift-L` | previous, next open file |
| `Space x` | close the file |
| `[g`, `]g` | previous, next problem |
| `Tab`, `Shift-Tab`, `Enter` | move through the completion menu, accept |
| `Ctrl-W` and an arrow | go to another window |

With a language server for the file:

| Key | Action |
|---|---|
| `gd`, `gr`, `gi`, `gy` | go to definition, references, implementation, type |
| `K` | documentation |
| `Space r`, `Space a`, `Space f` | rename, code action, format |

`setup.sh` does not install language servers. Neovim uses these when they are installed:

| Language | Install |
|---|---|
| C, C++ | `sudo apt install clangd`, and `clang-format` to format |
| Python | `sudo apt install python3-pylsp`, and `python3-autopep8` to format |
| Dart | included in the Dart and Flutter SDK |

- Nothing changes on save. Spaces at the end of a line show as yellow dots.
- Indentation is 4 spaces, an `.editorconfig` file in a project can change it.
- `y` and `p` work inside Neovim only. To copy to other programs, hold `Shift` and select with
  the mouse, then use the copy key of the terminal.
- **Update Neovim:** change the version and checksums in `console/setup.sh` and run it again.
- **Update the plugins:** run `:packupdate`, then `:write` to accept. The versions are in
  `nvim-pack-lock.json`, commit it to get the same ones on every computer.

## License
[MIT](LICENSE). `console/dotfiles/.config/dircolors` is from
[Nord dircolors](https://github.com/nordtheme/dircolors), see
[LICENSE-nord-dircolors](LICENSE-nord-dircolors).
