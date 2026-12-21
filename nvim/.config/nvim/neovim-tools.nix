# External Neovim tools
#
# NixOS:        environment.systemPackages = import ./neovim-tools.nix { inherit pkgs; };
# Home Manager: home.packages = import ./neovim-tools.nix { inherit pkgs; };
#
# First version migrated from Mason on 2026-12-18
# Intelephense is unfree; the caller must permit it in its Nixpkgs configuration.
{ pkgs }:

with pkgs;
[
  # Runtime needed for Go development
  go

  # Ansible YAML LSP
  ansible-language-server

  # CSS Linter
  stylelint

  # Dockerfile, Compose and Bake LSP
  docker-language-server

  # Dockerfile Linter
  hadolint

  # Git commit message Linter - length, punctuation, empty lines, etc.
  gitlint

  # Go Formatter for imports - automatically add/remove imports
  gotools # Provides goimports

  # Go Formatter for imports - group them into stdlib, dependencies and project group
  goimports-reviser

  # Go Linter and Formatter
  golangci-lint

  # Go struct tag editor - add/remove tags, e.g. `json:`
  gomodifytags

  # Go LSP
  gopls

  # HTML, JSON and ESLint LSPs
  vscode-langservers-extracted # Mason: html-lsp, json-lsp

  # JavaScript and TypeScript Linter - a daemon for faster startup, wrapping around project-local ESLint
  eslint_d

  # Lua LSP
  lua-language-server

  # Lua Linter
  lua51Packages.luacheck

  # Lua Formatter
  stylua

  # Markdown Formatter - generate/update the table of contents
  markdown-toc

  # Markdown Linter
  markdownlint-cli

  # Markdown LSP
  marksman

  # Nix LSP
  nil

  # PHP LSP
  intelephense # Unfree

  # PHP Coding Style Linter and Formatter - phpcs and phpcbf commands
  phpPackages.php-codesniffer

  # PHP Linter
  phpstan

  # Python LSP
  python3Packages.python-lsp-server

  # Python LSP and static type checker / Linter
  basedpyright

  # Python Linter and Formatter
  ruff

  # Shell Linter
  shellcheck

  # TypeScript LSP - drop when all my projects have migrated to TypeScript >= 7.0
  typescript-language-server

  # TypeScript 7 LSP (and compiler) - tsc command
  typescript

  # Prose Linter
  vale

  # -------------------------------------------
  # Treesitter dependencies (to download and compile the parsers)
  # -------------------------------------------

  # Treesitter parser generator and compiler
  tree-sitter

  # Native compiler toolchain for Treesitter parsers
  gcc

  # Downloading and extracting parser sources
  curl
  gnutar
]
