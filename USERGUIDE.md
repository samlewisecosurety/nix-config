# User Guide

This repository configures a development environment with Nix and Home Manager.
It covers the shell, Git, tmux, Neovim, GitHub reviews, and a macOS desktop
setup. `README.md` contains the shorter installation instructions.

## Machine profiles

| Profile | Machine | Home directory |
| --- | --- | --- |
| `slewis` | Apple Silicon macOS (`aarch64-darwin`) | `/Users/slewis` |
| `saml` | x86-64 Linux, intended for WSL | `/home/saml` |

The profiles share most configuration, including the Git identity. The macOS
desktop configuration is only enabled on Darwin. WSL clipboard support assumes
Windows interoperability. The usernames, home directories, and architectures
are fixed in `flake.nix`; adjust them before using this on a different account.

## Install and update

Nix with flakes enabled is required. Run commands from the repository root.
`flake.lock` pins Nixpkgs and Home Manager; normal builds and switches use those
versions. The flake follows `nixos-unstable` when its inputs are updated.

Build without activating to check the macOS configuration:

```sh
nix build .#homeConfigurations.slewis.activationPackage --no-link
```

For WSL, use `.#homeConfigurations.saml.activationPackage`. Building for a
different operating system or architecture generally requires a suitable native
or remote builder.

Before first activation, inspect existing files that Home Manager will manage,
such as `~/.zshrc`, `~/.gitconfig`, `~/.config/nvim/init.lua`, and
`~/.config/gh-dash/config.yml`. Home Manager normally stops on conflicting
files; review and back up anything you want to keep rather than overwriting it.
On macOS, activation also attempts to set the wallpaper on yabai spaces and may
temporarily change focus.

To bootstrap the macOS profile with the pinned Home Manager:

```sh
nix run --inputs-from . home-manager -- switch --flake .#slewis
```

After Home Manager is installed, apply changes with the appropriate profile:

```sh
home-manager switch --flake .#slewis  # macOS
home-manager switch --flake .#saml    # WSL
```

Git-backed flakes only see files tracked by Git. When you add a new module that
the flake imports, add it to Git before building or switching. A regular switch
does not update `flake.lock`; run `nix flake update` only when you intend to
update the inputs, then review and test the resulting changes.

Home Manager configures Zsh but does not make it your login shell. Run `exec zsh`
to start it, or configure your login shell separately. Ensure Nix profile
initialization is enabled in your login environment.

## Shell and tools

Zsh starts in your home directory, even when launched from another directory.
It enables completion, autosuggestions, syntax highlighting, fzf integration,
the Starship prompt, and zoxide. The prompt shows the current directory, Git
branch, Terraform workspace when applicable, and command duration.

| Alias | Command or purpose |
| --- | --- |
| `ll` | Detailed listing with `eza` |
| `lt` | Two-level directory tree |
| `cat` | `bat` |
| `c` | Clear the terminal |
| `vim` | `nvim` |
| `tf` | `terraform` |
| `ga`, `gph`, `gpl`, `gch` | `git add`, `push`, `pull`, `checkout` |
| `..` | Go to the parent directory |
| `t`, `ta`, `tn`, `tls` | Start tmux, attach to a named session, create a named session, list sessions |

For example, `tn work` creates a tmux session called `work`, and `ta work`
attaches to it.

Installed tools include Git, GitHub CLI, ripgrep, fd, fzf, jq, yq, curl, wget,
ShellCheck, OpenCode, Azure CLI with the Log Analytics extension, Terraform,
Snowflake CLI, Graphviz, GCC, Make, Go, Node.js, pnpm, TypeScript, ESLint,
Prettier, Python with pip and virtualenv, pipx, uv, Rust, Cargo, SQLite,
VisiData, GnuPG, OpenSSH, and VS Code. Linux also gets `perf`; macOS gets
`colima`. Terraform and VS Code are explicitly permitted unfree packages.
Snowflake's Nix build disables some upstream checks; a successful build is not a
guarantee of runtime behavior.

## Git

Both profiles configure the following default identity for new commits:

```text
name:  samlewisecosurety
email: slewis@ecosurety.com
```

Repository-specific Git configuration or environment variables can override
it. Check the effective identity in a repository with:

```sh
git config user.name
git config user.email
```

## tmux

Start tmux with `tmux` or `t`. The prefix is `Ctrl-a`, not the default
`Ctrl-b`. Press the prefix followed by `Ctrl-a` to send a literal `Ctrl-a` to
the application in the pane. Standard tmux commands still use the configured
prefix; for example, `Ctrl-a`, then `d` detaches.

| Keys | Action |
| --- | --- |
| `Ctrl-a`, then `g` | Open the GitHub dashboard in a popup |
| `Ctrl-Shift-c` | Enter tmux copy mode |
| `Ctrl-Shift-v` | Paste the tmux buffer |

The terminal must pass the `Ctrl-Shift` combinations through to tmux. Mouse
support is enabled; windows and panes start numbering at 1. The status bar is
at the top and refreshes every minute, showing the GitHub review-request count
and the date and time. Clipboard copying uses `pbcopy` on macOS and `clip.exe`
on Linux, so the latter requires WSL interoperability and `clip.exe` on `PATH`.

After changing tmux configuration, start a new tmux server or reload its config
in an existing session with `Ctrl-a`, then `:`, followed by:

```text
source-file ~/.config/tmux/tmux.conf
```

## Neovim

Run `nvim`, `vim`, or `vi`. Neovim is the default editor. Both `<leader>` and
`<localleader>` are **Space**: `Space ff` means press Space, then `f` twice.
Unless stated otherwise, the mappings below work in normal mode.

The editor uses absolute and relative line numbers, four-space indentation,
no line wrapping, a visible sign column, a highlighted cursor line, and the
system clipboard. It uses the Nordic colorscheme and a Lualine status line.
Which-key shows available mapping groups.

### Files and navigation

| Keys | Action |
| --- | --- |
| `Space fe` | Toggle the Neo-tree file explorer |
| `Space ff` | Find files with Telescope |
| `Space fg` | Search file contents with Telescope |
| `Space fb` | Find open buffers |
| `Space fh` | Search Neovim help |
| `Space ha` | Add the current file to Harpoon |
| `Space hh` | Open the Harpoon menu |
| `Space h1` through `Space h4` | Open Harpoon entries 1 through 4 |

Neo-tree shows dotfiles and Git-ignored files and follows the current file.
Telescope live grep uses ripgrep.

### Language support and formatting

When a language server attaches, these buffer-local mappings become available:

| Keys | Action |
| --- | --- |
| `gd` / `gr` | Go to definition / references |
| `Space lh` | Hover documentation |
| `Space ls` | Signature help |
| `Space rn` | Rename symbol |
| `Space ca` | Code action |

`Space cf` formats the buffer; in visual mode it requests formatting of the
selection. Formatting also runs on save, with LSP formatting as a fallback.
The configured formatters are Ruff for Python, gofmt for Go, rustfmt for Rust,
Stylua for Lua, and Prettier for JavaScript, TypeScript, JSON, YAML, and
Markdown. Range formatting depends on the formatter's capabilities.

Mason is configured to install Pyright, gopls, rust-analyzer, ts_ls, and ESLint
language servers, along with Ruff, Stylua, and Prettier. Server attachment still
depends on the file and project. In insert mode, `Ctrl-Space` opens completion,
`Ctrl-e` cancels it, `Tab` and `Shift-Tab` change the selection, and `Enter`
confirms it.

| Keys | Diagnostics |
| --- | --- |
| `Space ld` | Show diagnostic at the cursor |
| `[d` / `]d` | Previous / next diagnostic |
| `Space xx` / `Space xd` | Workspace / current-buffer diagnostics in Trouble |
| `Space xl` / `Space xq` | Location list / quickfix list in Trouble |

### Review local changes

Gitsigns marks changed lines in the sign column. These mappings act on the hunk
at or near the cursor:

| Keys | Action |
| --- | --- |
| `Space gn` / `Space gN` | Next / previous change |
| `Space gi` | Preview the hunk |
| `Space ga` | Stage the hunk |
| `Space gr` | Reset the hunk, discarding its local changes |
| `Space gb` | Show full blame for the current line |

Use `:DiffviewOpen` to inspect a local diff and `:DiffviewClose` to close it.
For GitHub PR review comments, use Octo as described below; Gitsigns staging and
resetting operate on local changes, not GitHub review approvals.

### Debugging and folding

| Keys | Debugging action |
| --- | --- |
| `Space db` | Toggle breakpoint |
| `Space dc` | Start or continue debugging |
| `Space do` / `Space di` | Step over / into |
| `Space du` | Toggle the debug UI |

The debug UI opens and closes with a debug session. Python debugging uses
`python3` and needs `debugpy`; Go debugging needs Delve; Rust debugging expects
`codelldb` in Mason's `bin` directory and prompts for the executable. These
adapters are not all installed by the configuration automatically.

For folding, `zR` and `zM` open and close all folds. `zr` opens folds except
specified kinds, and `zm` closes folds with a count. The config includes
Treesitter and runs `:TSUpdate` as its build step, but does not declare a parser
list or explicit highlighting setup.

### Plugin and tool installation

Neovim bootstraps lazy.nvim and downloads its plugins at runtime. Mason also
downloads language servers and formatters. Initial setup and updates need network
access, and these plugin/tool versions are not pinned by this flake. Use
`:Lazy`, `:Mason`, and `:checkhealth` to inspect their status. Python and Ruby
Neovim providers are disabled; this does not disable Python language support.

## GitHub reviews

Authenticate once with `gh auth login`, and check access with `gh auth status`.
The review launcher targets github.com and needs access to the relevant
repositories. The configuration installs `gh-dash` and registers it as a GitHub
CLI extension.

### Find a pull request

Run `gh dash`, or use `Ctrl-a`, then `g` inside tmux. The configured PR sections
are **Review requests**, **Ecosurety PRs**, and **My PRs**.

| Key | Dashboard action |
| --- | --- |
| `h` / `l` | Previous / next section |
| `j` / `k` | Move through PRs |
| `/` | Edit the current section's GitHub search query; Enter runs it |
| `r` | Refresh the current section |
| `d` | View the selected PR's diff; quit the pager to return |
| `c` | Comment on the selected PR; `Ctrl-d` submits, `Esc` cancels |
| `v` | Approve the selected PR, following the prompt |
| `R` | Open the selected PR in Neovim using the custom review launcher |
| `?` / `q` | Show help / quit |

`R` is a custom PR binding and can override a default dashboard binding. Query
changes made with `/` are temporary: edit `home/github-review.nix` and switch
the Home Manager configuration to change the default filters. For example,
`is:open` searches open PRs without limiting them to your review requests.
Use `?` for the installed dashboard version's complete key list.

You can also search from the shell:

```sh
gh search prs --review-requested=@me --state=open
gh search prs --owner Ecosurety-Technical-Team --state=open
```

The tmux status count polls open review requests every minute. `?` indicates
the query failed, for example because authentication or networking failed. The
count is limited to 1,000 search results; it is not a desktop notification.

### Open and review a PR

Select a PR in gh-dash and press `R`, or run:

```sh
gh-review OWNER/REPO 123
```

The launcher clones the base repository if needed, fetches the PR head, creates
a detached Git worktree, and opens the PR in Neovim using Octo. It uses these
paths by default:

```text
~/reviews/repos/OWNER/REPO
~/reviews/worktrees/OWNER/REPO/pr-123
```

Set `GH_REVIEW_ROOT` before launching to use a different root. If the worktree
already exists, it is reused **without fetching or updating it**. It may contain
local changes or an older PR head. Inspect those changes before updating or
removing the worktree.

In the Octo PR buffer:

1. Run `:Octo review` to start or resume a review. Use `:Octo review browse`
   to inspect without starting one.
2. Navigate changed files with `]q` and `[q`, or select a file in the panel.
   `]u` and `[u` navigate unviewed files.
3. To comment on a line in the diff, move to it and press `Space ca`. For a
   range, select lines in visual mode first. Write the comment and use `:w` to
   save it to the pending review.
4. Run `:Octo review comments` to inspect pending comments.
5. Run `:Octo review submit`, enter an optional overall comment, and press
   `Esc` to return to normal mode. Press `Ctrl-m` to submit comments only,
   `Ctrl-a` to approve, or `Ctrl-r` to request changes.

`:Octo review close` returns to the PR, and `:Octo review discard` deletes a
pending review. Use `:help octo` or `:checkhealth octo` for more information.
Octo's local leader is Space in this configuration; its inline-comment binding
is distinct from the LSP code-action binding and applies in the review buffer.

### Clean up a review

Exit Neovim and any shell in the worktree, then list or remove worktrees from
the corresponding repository clone:

```sh
git -C ~/reviews/repos/OWNER/REPO worktree list
git -C ~/reviews/repos/OWNER/REPO worktree remove \
  ~/reviews/worktrees/OWNER/REPO/pr-123
```

If `GH_REVIEW_ROOT` was set, substitute that root for `~/reviews`. Git normally
refuses to remove a worktree with uncommitted changes: inspect and preserve them
before removal. The repository clone remains available for future reviews.
Opening the PR again after removal fetches its current head into a new worktree.

## macOS desktop

The Darwin profile configures yabai, skhd, Ghostty settings, and a Mandelbrot
wallpaper. Ghostty itself is not installed by this configuration. Yabai uses BSP
tiling, automatically balances windows, and uses 8-pixel gaps and padding. The
wallpaper activation step attempts to visit non-fullscreen spaces and then
restore the originally focused space.

After first activation, grant yabai and skhd Accessibility access in macOS
System Settings, then restart their user agents:

```sh
launchctl kickstart -k gui/$(id -u)/org.nix-community.home.yabai
launchctl kickstart -k gui/$(id -u)/org.nix-community.home.skhd
```

The configuration does not install yabai's privileged scripting addition;
operations that depend on it may not work. Wallpaper setup also requires a
working graphical session and queryable yabai.

| Keys | Window action |
| --- | --- |
| `Option-h/j/k/l` | Focus west / south / north / east |
| `Shift-Option-h/j/k/l` | Move a window west / south / north / east |
| `Option-e` / `Shift-Option-e` | Toggle parent zoom / fullscreen zoom |
| `Option-s` / `Option-r` / `Option-b` | Toggle split / rotate / balance |
| `Ctrl-Option-h/j/k/l` | Resize the corresponding edge |
| `Option-1` through `Option-9` | Focus a numbered space |
| `Shift-Option-1` through `Shift-Option-9` | Move a window to a numbered space |

## Configuration map

| Path | Purpose |
| --- | --- |
| `flake.nix`, `flake.lock` | Inputs, machine profiles, package policy, and pinned revisions |
| `home.nix`, `home/default.nix` | Home Manager entry points and imports |
| `home/packages.nix` | Shared and platform-specific packages |
| `home/shell.nix` | Zsh, aliases, Starship, and zoxide |
| `home/git.nix` | Git identity |
| `home/tmux.nix` | tmux settings, status, and popup |
| `home/neovim.nix` | Neovim settings, plugins, and mappings |
| `home/github-review.nix` | Dashboard sections, extension registration, and review scripts |
| `home/darwin-desktop.nix` | macOS window manager, shortcuts, Ghostty, and wallpaper |
| `assets/mandelbrot-set.jpg` | macOS wallpaper source |
