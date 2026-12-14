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

            overlays = [
              (final: prev: {
                python3Packages = prev.python3Packages.overrideScope (_: pythonPrev: {
                  # Upstream tests are incompatible with this Python 3.14 package set.
                  snowflake-connector-python = pythonPrev.snowflake-connector-python.overridePythonAttrs (_: {
                    doCheck = false;
                    dontCheckRuntimeDeps = true;
                  });
                });

                snowflake-cli = (prev.snowflake-cli.override {
                  python3Packages = final.python3Packages;
                }).overridePythonAttrs (_: {
                  doCheck = false;
                });
              })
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
