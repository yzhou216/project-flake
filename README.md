<!--
SPDX-FileCopyrightText: 2026 Yiyu Zhou <yiyu@yiyuzhou.io>

SPDX-License-Identifier: GPL-3.0-or-later
-->

# project-flake

Nix flake templates of new projects, which layer on one another.  Every
project starts from `base`, and a language template adds its own files on
top, without changing any file of `base`.

| Template | Contents                                                                                                                                                         |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `base`   | flake-parts flake with a development shell, REUSE and treefmt checks, direnv, EditorConfig, Emacs directory variables, and a workflow that runs `nix flake check` |
| `rust`   | Cargo crate, its package and checks, Rust tools in the shell, and nightly rustfmt                                                                                |

## Starting a project

```sh
mkdir NAME && cd NAME && git init
nix flake init -t github:yzhou216/project-flake       # base
nix flake init -t github:yzhou216/project-flake#rust  # optional
grep -rl project-name . --exclude-dir=.git | xargs sed -i 's/project-name/NAME/g'
git add -A && nix flake check
```

The placeholder `project-name` stands for the name of the project in
`flake.nix`, `README.md`, and `Cargo.toml`.  The first `direnv allow` or
`nix flake check` writes `flake.lock`.

## Adding a template

`flake.nix` of `base` imports every module directly under `flake/`, so a
language template adds modules such as `flake/package.nix` there rather than
editing a file of `base`.  `nix flake init` refuses to overwrite a file whose
contents differ, so a template holds only files that `base` lacks.  The
default shell takes the programs, inputs, and variables that modules give in
`shell.packages`, `shell.inputsFrom`, and `shell.env`.

Add the template to `flake.templates` in the root `flake.nix` and its
combination with `base` to `tests/templates`, which inits each combination
into a scratch repository and runs `nix flake check` there.
