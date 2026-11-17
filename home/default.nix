{ ... }:

{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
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
