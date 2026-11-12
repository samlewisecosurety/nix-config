{ pkgs, ... }:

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
  home.homeDirectory = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/saml" else "/home/saml";
  home.stateVersion = "24.11";

  programs.home-manager.enable = true;
}
