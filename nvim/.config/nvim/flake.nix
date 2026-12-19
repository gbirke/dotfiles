{
  description = "External Neovim language servers, linters and formatters";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = pkgs: import ./neovim-tools.nix { inherit pkgs; };

      # Only permit the proprietary language server in this standalone flake.
      # When importing the list into a host config, configure this on that host.
      pkgsFor = system: import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg:
          nixpkgs.lib.getName pkg == "intelephense";
      };
    in
    {
      # nix develop
      devShells = forAllSystems (system:
        let pkgs = pkgsFor system;
        in {
          default = pkgs.mkShell {
            packages = packagesFor pkgs;
          };
        }
      );

      # nix profile install . (or nix build)
      packages = forAllSystems (system:
        let pkgs = pkgsFor system;
        in {
          default = pkgs.buildEnv {
            name = "neovim-tools";
            paths = packagesFor pkgs;
            pathsToLink = [ "/bin" ];
          };
        }
      );

      # Reuse the host's Nixpkgs instance when integrating into an existing flake.
      # The host must allow Intelephense (see pkgsFor above).
      nixosModules.default = { pkgs, ... }: {
        environment.systemPackages = packagesFor pkgs;
      };

      homeManagerModules.default = { pkgs, ... }: {
        home.packages = packagesFor pkgs;
      };
    };
}
