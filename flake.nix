{
  description = "Cross-platform Home Manager configuration";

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
      username = "saml";

      mkHome = system:
        let
          pkgs = import nixpkgs {
            inherit system;

            config.allowUnfreePredicate = pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "terraform"
              ];
          };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;

          modules = [
            ./home.nix
          ];
        };
    in {
      homeConfigurations = {
        # Preserve the original Linux entry point.
        "${username}" = mkHome "x86_64-linux";
        "${username}-x86_64-linux" = mkHome "x86_64-linux";
        "${username}-aarch64-linux" = mkHome "aarch64-linux";
        "${username}-aarch64-darwin" = mkHome "aarch64-darwin";
        "${username}-x86_64-darwin" = mkHome "x86_64-darwin";
      };
    };
}
