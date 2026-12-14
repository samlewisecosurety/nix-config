# Home Manager configuration

The `saml` configuration targets x86_64 WSL Linux (`/home/saml`); `slewis`
targets Apple Silicon macOS (`/Users/slewis`). The existing Git identity is
shared by both configurations. Nix flakes must be enabled.

## First activation on macOS

From this repository, build first without changing any dotfiles:

```sh
nix build .#homeConfigurations.slewis.activationPackage --no-link
```

Inspect any existing dotfiles that Home Manager would manage, including
`~/.config/nvim/init.lua`, `.zshrc`, and `.gitconfig`. Home Manager normally
stops on conflicting files; do not remove or overwrite them without reviewing
and backing them up. Once ready and approved, bootstrap using the Home Manager
version pinned by this flake:

```sh
nix run --inputs-from . home-manager -- switch --flake .#slewis
```

Home Manager installs and configures Zsh but does not change the account's login
shell. Start it with `exec zsh`, or configure the login shell separately if
desired. Ensure Nix's profile initialization is enabled in the login environment.

The macOS profile also starts yabai and skhd and manages Ghostty. After its first
activation, grant Accessibility permission to both yabai and skhd in System
Settings > Privacy & Security > Accessibility, then restart the services with
`launchctl kickstart -k gui/$(id -u)/org.nix-community.home.yabai` and
`launchctl kickstart -k gui/$(id -u)/org.nix-community.home.skhd`. This configuration does
not install yabai's privileged scripting addition.

## Subsequent updates

After changing this repository, run the appropriate command:

```sh
home-manager switch --flake .#saml    # WSL x86_64
home-manager switch --flake .#slewis  # Apple Silicon macOS
```

These use the existing lock file; `nix flake update` updates the pinned inputs
only when desired. A build for the other operating system generally requires a
native or remote builder for that system.

On WSL, tmux clipboard copying requires Windows interoperability and `clip.exe`
on PATH. On macOS it uses `pbcopy`. Neovim downloads plugins and Mason tools at
runtime, so they require network access and are not pinned by the flake; its
debugger adapters and `rustfmt` may require additional installation.

## GitHub reviews

Authenticate with `gh auth login`, then open `gh dash` or press `C-a g` in
tmux. The dashboard lists review requests, Ecosurety PRs, and your PRs. Select a
PR and press `R` to open it in Neovim. `gh-review OWNER/REPO NUMBER` does the
same from the shell. It clones repositories under `~/reviews/repos` and creates
detached worktrees under `~/reviews/worktrees`; set `GH_REVIEW_ROOT` to change
the root. Existing worktrees are reused without fetching or changing their files,
so update or remove them manually when you want a newer PR head.

In the Octo PR buffer, use `:Octo review` to start or resume a review and
`:Octo review submit` to comment, approve, or request changes. Use `:Octo review
browse` to inspect without starting a review, or `:DiffviewOpen` for local diffs.
See `:help octo` for inline comments and review bindings. The tmux status bar
polls the review-request count every minute; `?` means the GitHub query failed.
The search count is limited to 1000 results. This is a polling indicator, not a
desktop notification. The review launcher currently targets github.com.
