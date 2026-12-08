# SPDX-FileCopyrightText: 2026 Yiyu Zhou <yiyu@yiyuzhou.io>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  description = "Templates of new projects, which layer on one another";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, nixpkgs, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.treefmt-nix.flakeModule ];
      systems = nixpkgs.lib.systems.flakeExposed;

      flake.templates = rec {
        default = base;
        base = {
          path = ./templates/base;
          description = "Flake, direnv, EditorConfig, Emacs, REUSE, treefmt and CI";
        };
        rust = {
          path = ./templates/rust;
          description = "Rust crate, to init after the base template";
        };
      };

      perSystem =
        { pkgs, ... }:
        let
          # Rustfmt with the unstable settings of the rust template turned on
          rustfmt = pkgs.rustfmt.override { asNightly = true; };
        in
        {
          devShells.default = pkgs.mkShell { packages = [ pkgs.reuse ]; };

          checks.reuse = pkgs.runCommandLocal "reuse-lint" { nativeBuildInputs = [ pkgs.reuse ]; } ''
            reuse --root ${./.} lint
            touch "$out"
          '';

          treefmt = {
            projectRootFile = "flake.nix";
            programs = {
              nixfmt.enable = true;
              rumdl-format.enable = true;
              rustfmt = {
                enable = true;
                package = rustfmt;
                edition = "2024";
              };
              shfmt = {
                enable = true;
                indent_size = 2;
              };
              taplo.enable = true;
              yamlfmt = {
                enable = true;
                settings.formatter.retain_line_breaks_single = true; # Blank line after the license
              };
            };
          };
        };
    };
}
