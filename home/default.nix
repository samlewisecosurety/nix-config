{ ... }:

{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./github-review.nix
    ./tmux.nix
    ./neovim.nix
    ./darwin-desktop.nix
  ];

  home.sessionPath = [
    "$HOME/.nix-profile/bin"
  ];

  home.stateVersion = "24.11";

  programs.home-manager.enable = true;
}
