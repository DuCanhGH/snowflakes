{ pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };
  muse-glimmer = pkgs.homa.callPackage ./muse-glimmer.nix { };
  qwen-27b = pkgs.homa.callPackage ./qwen-27b.nix { };
  qwen-35b-a3b = pkgs.homa.callPackage ./qwen-35b-a3b.nix { };
  qwen-flash = pkgs.homa.callPackage ./qwen-flash.nix { };
  models-preset =
    muse-glimmer.presets // qwen-27b.presets // qwen-35b-a3b.presets // qwen-flash.presets;
in
{
  inherit (common) qwen-thinking-params qwen-pi-params;
  inherit models-preset;
  pi = pkgs.homa.mkPiModelsFromPreset models-preset (
    muse-glimmer.pi // qwen-27b.pi // qwen-35b-a3b.pi // qwen-flash.pi
  );
}
