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
    {
      # Package metadata of Cargo.toml, which the other modules read too
      _module.args.crate = (lib.importTOML ../Cargo.toml).package;

      packages = {
        default = config.packages.${crate.name};
        ${crate.name} = pkgs.rustPlatform.buildRustPackage {
          pname = crate.name;
          inherit (crate) version;
          src = lib.fileset.toSource {
            root = ../.;
            fileset = lib.fileset.unions [
              ../Cargo.toml
              ../Cargo.lock
              ../src
            ];
          };
          cargoLock.lockFile = ../Cargo.lock;
          meta = {
            inherit (crate) description;
            homepage = crate.repository;
            license = lib.licenses.gpl3Plus;
            mainProgram = crate.name;
          };
        };
      };

      checks.package = config.packages.default; # Its build runs the tests
    };
}
