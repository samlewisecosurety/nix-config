{ ... }:

{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./tmux.nix
    ./neovim.nix
  ];

  home.sessionPath = [
    "$HOME/.nix-profile/bin"
  ];

  home.username = "saml";
  home.homeDirectory = "/home/saml";
  home.stateVersion = "24.11";

  programs.home-manager.enable = true;
}
