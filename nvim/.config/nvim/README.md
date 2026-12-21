# Neovim configuration

My personal Neovim configuration for NixOS and macOS.

The aim is to keep the Lua configuration platform-independent and reproducible, without using Nix to manage individual Neovim plugins or Mason to install external tools. Nix and Homebrew take care of external dependencies; Lua determines when and how Neovim uses them.

The migration is incremental: first replace Mason, then move plugin management to Neovim's built-in `vim.pack`. The target version is Neovim 0.13 or newer.

## Installation

Install Neovim and GNU Stow separately (NixOS config or Homebrew). From the root of the dotfiles repository:

```sh
stow nvim
```

This deploys the configuration to `~/.config/nvim`.

### Homebrew (macOS and possibly Linux)

```sh
brew bundle install
```

The [Brewfile](Brewfile) also uses the Go and npm package support of Homebrew Bundle to install goimports-reviser and Intelephense.

Make sure Neovim inherits a PATH containing:

- Homebrew's binary directory (configured using `brew shellenv`).
- Go's binary installation directory (`go env GOBIN`, or `go env GOPATH` followed by `/bin` if GOBIN is unset).
- npm's global binary directory (`npm prefix -g` followed by `/bin`).

### Nix

The [flake](flake.nix) contains a development shell and an installable package containing the external tools. It currently uses nixpkgs-unstable.

To try the configuration and tools without installing them into a profile, run
this from the directory containing `flake.nix`:

```sh
nix develop
nvim
```

The shell's `nvim` reads this checkout directly, including uncommitted changes.
Its plugins, data, state and cache are kept separately under
`${XDG_CACHE_HOME:-~/.cache}/nvim-dev/`, rather than the normal Neovim
directories. The first launch may need to download plugins. The isolation
applies to `nvim` only, not to other commands in the shell.

Commit the Nix files and the generated `flake.lock` to version control so that the standalone flake uses a reproducible Nixpkgs revision.

### NixOS and Home Manager integration

For declarative installation as part of an existing configuration, import [neovim-tools.nix](neovim-tools.nix) directly, using the existing configuration's `pkgs`. Adjust the relative path to the file as needed.

NixOS:

```nix
environment.systemPackages =
  import ./neovim-tools.nix { inherit pkgs; };
```

Home Manager:

```nix
home.packages =
  import ./neovim-tools.nix { inherit pkgs; };
```

Example of a NixOS flake configuration that uses the dotfiles repo as an input:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    neovim-tools = {
      url = "github:YOUR_USERNAME/dotfiles?dir=nvim/.config/nvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, neovim-tools, ... }: {
    nixosConfigurations.desktop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        ./configuration.nix
        neovim-tools.nixosModules.default
      ];
    };
  };
}
```

NixOS labels the [Intelephense](https://intelephense.com/) PHP language server as proprietary. You need to allow it your Nixpkgs configuration. The standalone flake already does this. For an existing NixOS or standalone Home Manager configuration, add it to the existing unfree-package policy, for example:

```nix
nixpkgs.config.allowUnfreePredicate = pkg:
  lib.getName pkg == "intelephense";
```

If Home Manager uses the system's Nixpkgs instance, configure the policy in NixOS instead.

## External tools: Manifests replace Mason

The [Brewfile](Brewfile) and [neovim-tools.nix](neovim-tools.nix) serve both as installation manifests and as an inventory of language servers, linters and formatters. Packages are grouped by language, with comments describing their purpose.

The two manifests are maintained manually. Package names may differ between Nixpkgs, Homebrew, Mason and Neovim. A single package may also provide several executables.

### Finding tools

| What | Where |
| --- | --- |
| Discover tools by language and category | [Mason Registry](https://mason-registry.dev/registry/list) |
| LSP configurations, command names and setup instructions | `:help lspconfig-all` / [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) |
| Supported linters | [nvim-lint](https://github.com/mfussenegger/nvim-lint#available-linters) |
| Supported formatters | `:help conform-formatters` / [Conform](https://github.com/stevearc/conform.nvim) |
| Nixpkgs package names | [NixOS package search](https://search.nixos.org/packages) |
| Homebrew formulae | [Homebrew Formulae](https://formulae.brew.sh/) |

You can use the Mason Registry even without the Mason plugin. Example searches:

```text
language:python category:lsp
language:php category:formatter
language:go category:linter
```

### Adding or replacing a tool

1. Check the documentation for an existing LSP configuration, linter or formatter definition in the relevant plugin.
2. Find the package names in Nixpkgs and Homebrew and confirm which executable they provide.
3. Add the package and a description to both manifests, then install it on the current system.
4. Update the corresponding Lua configuration:
   - **LSP:** Enable its configuration with `vim.lsp.enable()`. Use `vim.lsp.config()` for server-specific overrides if necessary.
   - **Linting:** Update `nvim-lint`'s `linters_by_ft`.
   - **Formatting:** Update Conform's `formatters_by_ft`, including formatter order or fallback rules if needed.
5. Check that the tool is available and works in a corresponding project.

Prefer tools on PATH over hardcoded platform-specific installation paths. Keep project-specific tooling and versions (e.g. ESLint or PHPStan) in the project where appropriate; the global tools are defaults, not a replacement for project dependencies.

### Updating tools

- Homebrew: `brew bundle install` installs missing tools and normally upgrades existing ones.
- Standalone Nix flake: `nix flake update` updates the locked inputs. Rebuild, re-enter the development shell or upgrade the installed profile package as appropriate.
- NixOS or Home Manager: update the host's Nixpkgs input and apply the configuration as usual.

The manifests synchronize the choice of tools, not their versions. The Nix flake lock pins Nixpkgs; Homebrew installs the versions available from its package sources.

## Plugin management

The planned plugin manager is Neovim's built-in `vim.pack`. Lua and its plugin lockfile should be the source of truth for plugin selection and versions across platforms.

Once the migration is complete:

- Declare plugins in Lua using `vim.pack.add()`.
- Update plugins deliberately using `vim.pack.update()`.
- Commit the plugin lockfile whenever plugin versions change.
- Consult `:help vim.pack` for the available commands and APIs.

External binaries required by plugins belong in the package manifests, not in the plugin manager.

## Troubleshooting

| Command | Purpose |
| --- | --- |
| `:checkhealth` | General Neovim and plugin health checks |
| `:checkhealth vim.lsp` | Enabled LSP configurations and active clients |
| `:ConformInfo` | Available and configured formatters, log location |
| `:lua print(vim.env.PATH)` | PATH inherited by Neovim |
| `:lua print(vim.fn.exepath("stylua"))` | Actual location of an executable (empty if not found on PATH) |
| `:set filetype?` | File type used to select LSPs, linters and formatters |

If a tool is available in the terminal but not in Neovim, check the environment Neovim was launched with. If a LSP is enabled but not running, check its executable and project root markers (files in the project root that "trigger" its activation).

Some tools prefer project-local executables. For some languages, NeoVim may prefer running the locally installed formatter or linter over the globally one.

During migration from Mason, use `:lua print(vim.fn.exepath("tool-name"))` to ensure that tools are no longer resolved from Mason's installation directory.
