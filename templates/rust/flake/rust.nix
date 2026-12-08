# SPDX-FileCopyrightText: 2026 Yiyu Zhou <yiyu@yiyuzhou.io>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  perSystem =
    {
      config,
      lib,
      pkgs,
      crate,
      ...
    }:
    let
      # Rustfmt with the unstable settings of rustfmt.toml turned on
      rustfmt = pkgs.rustfmt.override { asNightly = true; };
    in
    {
      shell = {
        inputsFrom = [ config.packages.default ];
        packages = [
          rustfmt
        ]
        ++ (with pkgs; [
          clippy
          rust-analyzer
        ]);
        env.RUSTFMT = lib.getExe rustfmt;
      };

      treefmt.programs.rustfmt = {
        enable = true;
        package = rustfmt;
        inherit (crate) edition;
      };
    };
}
