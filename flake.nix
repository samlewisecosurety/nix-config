{
  description = "Cross-platform Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {

      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      mkHome = { system, username, homeDirectory }:
        let
          pkgs = import nixpkgs {
            inherit system;

            config.allowUnfreePredicate = pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "terraform"
                "vscode"
              ];
          };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;

          modules = [
            ./home.nix
            { home = { inherit username homeDirectory; }; }
          ];
        };
    in {
      homeConfigurations = {
        saml = mkHome {
          system = "x86_64-linux";
          username = "saml";
          homeDirectory = "/home/saml";
        };
        slewis = mkHome {
          system = "aarch64-darwin";
          username = "slewis";
          homeDirectory = "/Users/slewis";
        };
      };
    };
}
