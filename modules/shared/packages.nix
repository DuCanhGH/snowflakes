{ pkgs, inputs, ... }:

with pkgs;
[
  vim
  wget
  vscode
  gh
  uv
  jdk21
  nodejs
  corepack
  stdenv.cc
  clang-tools
  fastfetch
  prismlauncher
  discord
  typst
  nixfmt
  nixfmt-tree
]
