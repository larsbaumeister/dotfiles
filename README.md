# dotfiles

fish + tide, tmux, AstroNvim, git, and a couple of scripts. Managed with
[GNU stow](https://www.gnu.org/software/stow/): every top-level directory is a
package that mirrors `$HOME`, and stow symlinks its files into place.
The files in this repo are the source of truth; there is no install script.

```
bash/   ~/.bashrc, ~/.bash_profile
bin/    ~/.local/bin/workspace_switcher   (tmux + fzf project picker, Ctrl-n in tmux)
fish/   ~/.config/fish/...                (config, fisher plugin list, tide prompt settings)
git/    ~/.gitconfig, ~/.config/git/ignore
nvim/   ~/.config/nvim                    (AstroNvim, plugins pinned in lazy-lock.json)
tmux/   ~/.tmux.conf                      (Kanagawa theme, TPM)
```

## Requirements

Install these with your package manager (names may differ slightly per distro).

| Software | Needed for |
| --- | --- |
| `git`, `stow` | cloning and linking this repo |
| `fish` | shell (make it the login shell: `chsh -s "$(command -v fish)"`) |
| `tmux` | terminal multiplexer |
| `neovim` | editor; a recent release (this setup runs on 0.12) |
| `fzf` | `workspace_switcher` |
| `lazygit` | git TUI, opened by `workspace_switcher` and from nvim |
| `ripgrep` | nvim search |
| `curl`, `unzip`, `tar`, `gzip` | fisher install, Mason downloading LSPs and tools |
| C compiler (`gcc` or `clang`) | building treesitter parsers |
| `python3` | Mason's `debugpy` |
| A [Nerd Font](https://www.nerdfonts.com/), set in your terminal emulator | icons in the tide prompt and nvim (on WSL: set it in Windows Terminal) |

Arch:

```sh
sudo pacman -S --needed git stow fish tmux neovim fzf lazygit ripgrep curl unzip tar gzip base-devel python
```

Debian / Ubuntu:

```sh
sudo apt update
sudo apt install git stow fish tmux neovim fzf lazygit ripgrep curl unzip tar gzip build-essential python3
```

On apt-based distros, check two things:

- `neovim` from apt is often too old for AstroNvim. Check `nvim --version`; if it is
  old, install a release from [neovim/neovim](https://github.com/neovim/neovim/releases) instead.
- `lazygit` is only packaged in newer releases (Debian 13+, Ubuntu 25.04+). If
  `apt` can't find it, drop it from the command and install it from
  [jesseduffield/lazygit](https://github.com/jesseduffield/lazygit/releases).

Language toolchains for the nvim language packs, installed through these version managers:

| Tool | Install | Needed for |
| --- | --- | --- |
| Node.js via [nvm.fish](https://github.com/jorgebucaran/nvm.fish) (a fisher plugin) | `nvm install v26.13.1` | TypeScript, Svelte, and Node-based LSPs |
| A JDK via [SDKMAN](https://sdkman.io) | `curl -s https://get.sdkman.io \| bash`, then `sdk install java` | Java / Spring Boot pack (jdtls) |

## Setup

```sh
git clone <this repo> ~/dotfiles
cd ~/dotfiles
stow */          # .stowrc sets --target=~ --no-folding
stow fish tmux   # or only some packages
```

If a file already exists in `$HOME`, stow refuses to overwrite it. `stow --adopt */`
moves the existing files into the repo and links them, then `git diff` shows what differed.

## Post-install

The repo tracks configs and plugin *lists*, not plugin code. After stowing, run
these once per machine, in order (later steps depend on earlier ones).

### 1. Make fish the login shell

```sh
chsh -s "$(command -v fish)"
```

Log out and back in (on WSL: close and reopen the terminal). Run the rest of the
steps in fish.

### 2. fish plugins (fisher)

`fish/.config/fish/fish_plugins` lists the plugins:
[fisher](https://github.com/jorgebucaran/fisher) itself,
[tide](https://github.com/IlanCosman/tide) (prompt),
[nvm.fish](https://github.com/jorgebucaran/nvm.fish) (Node versions), and
[sdkman-for-fish](https://github.com/reitzig/sdkman-for-fish) (`sdk` in fish).
Install fisher, then let it install everything in the list:

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update
```

Open a new shell: the tide prompt should appear. Don't run `tide configure`; the
prompt is set in `conf.d/tide-config.fish`.

### 3. Node.js (nvm.fish)

```fish
nvm install v26.13.1
```

`conf.d/00-env.fish` sets this as the default version, so new shells pick it up.
Check with `node --version`.

### 4. Java (SDKMAN)

```sh
curl -s https://get.sdkman.io | bash
```

Open a new shell, then install a JDK:

```fish
sdk list java       # pick a Temurin 25 identifier, e.g. 25.0.2-tem
sdk install java <identifier>
```

`nvim/.config/nvim/lua/plugins/jdtls.lua` points jdtls at
`~/.sdkman/candidates/java/25-tem`. If the JDK you installed has a different
name, check it with `ls ~/.sdkman/candidates/java` and update that path.

### 5. tmux plugins (TPM)

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Start `tmux` and press `prefix + I` (capital i) to install the plugins listed in
`.tmux.conf`. `~/.tmux` must be a real directory: remove any old symlink first.

### 6. Neovim

Start `nvim`. lazy.nvim bootstraps itself and installs the plugins. Then run:

```vim
:Lazy restore
```

This pins the plugins to the versions in `lazy-lock.json`. Restart nvim and let Mason
finish installing language servers (`:Mason` shows progress). Run `:checkhealth`
if something is missing.

### 7. Terminal font

Install a [Nerd Font](https://www.nerdfonts.com/) and select it in your terminal
emulator (on WSL: in Windows Terminal's profile settings). Without it, the icons in
the prompt and nvim show as boxes.

## Notes

- Files in `$HOME` are symlinks into this repo, so editing them in place edits the repo.
- `--no-folding` links files, not directories, so plugin managers writing into
  `~/.config/fish/functions` etc. don't write into the repo.
- New file to track: move it to the same relative path inside a package, run `stow <package>`.
- The tide prompt is set in `fish/.config/fish/conf.d/tide-config.fish` as globals,
  which override `tide configure`. Edit that file to change the prompt.
- Not tracked: plugin code, `fish_variables` (machine state), `~/.ssh`, sqlit connections/credentials.
