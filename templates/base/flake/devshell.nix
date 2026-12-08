# SPDX-FileCopyrightText: 2026 Yiyu Zhou <yiyu@yiyuzhou.io>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{ lib, ... }:
{
  perSystem =
    { config, pkgs, ... }:
    {
      # Parts of the default shell, which the modules of every template add to
      options.shell = {
        packages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Programs on the PATH of the shell";
        };
        inputsFrom = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Packages whose build inputs the shell takes";
        };
        env = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          description = "Environment variables of the shell";
        };
      };

      config = {
        shell.packages = [ pkgs.reuse ];
        devShells.default = pkgs.mkShell { inherit (config.shell) packages inputsFrom env; };
      };
    };
}
