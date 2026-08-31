{
  description = "WSL Ubuntu Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {

      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #codex.url = "github:openai/codex";
  };


  outputs = inputs@{ nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
      username = "saml";

      pkgs = import nixpkgs {

        inherit system;

        config.allowUnfreePredicate = pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [
            "terraform"
          ];
      };
    in {
      homeConfigurations.${username} =
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;

          #extraSpecialArgs = {

            #codex = inputs.codex;
          #};

          modules = [
            ./home.nix
          ];
        };
    };
}
