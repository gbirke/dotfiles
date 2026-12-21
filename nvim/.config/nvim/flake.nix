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
        let
          pkgs = pkgsFor system;
          devNvim = pkgs.writeShellScriptBin "nvim" ''
            if [ ! -f "$NVIM_DEV_CONFIG_DIR/init.lua" ]; then
              echo "Enter nix develop from the Neovim configuration directory." >&2
              exit 1
            fi

            config_dir="$NVIM_DEV_CONFIG_DIR"
            config_id="$(printf '%s' "$config_dir" | ${pkgs.coreutils}/bin/cksum | ${pkgs.coreutils}/bin/cut -d ' ' -f 1)"
            dev_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/nvim-dev/$config_id"
            export NVIM_APPNAME="$(${pkgs.coreutils}/bin/basename "$config_dir")"
            export XDG_CONFIG_HOME="$(${pkgs.coreutils}/bin/dirname "$config_dir")"
            export XDG_DATA_HOME="$dev_dir/data"
            export XDG_STATE_HOME="$dev_dir/state"
            export XDG_CACHE_HOME="$dev_dir/cache"
            exec ${pkgs.neovim}/bin/nvim "$@"
          '';
        in {
          default = pkgs.mkShell {
            packages = [ devNvim ] ++ packagesFor pkgs;
            shellHook = ''
              export NVIM_DEV_CONFIG_DIR="$PWD"
            '';
          };
        }
      );

      # nix profile install . (or nix build)
      packages = forAllSystems (system:
        let pkgs = pkgsFor system;
        in {
          default = pkgs.buildEnv {
            name = "neovim-tools";
            paths = [ pkgs.neovim ] ++ packagesFor pkgs;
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
