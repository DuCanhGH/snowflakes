{ lib, pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };
  qwen-35b-a3b = pkgs.homa.callPackage ./qwen-35b-a3b.nix { };
  models-preset = qwen-35b-a3b.presets;
in
{
  inherit (common) qwen-thinking-params qwen-pi-params;
  presets = lib.mapAttrsToList (alias: preset: preset // { inherit alias; }) models-preset;
  pi = pkgs.homa.mkPiModelsFromPreset models-preset qwen-35b-a3b.pi;
}
