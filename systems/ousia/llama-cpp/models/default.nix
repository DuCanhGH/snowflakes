{ pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };
  qwen-27b = pkgs.homa.callPackage ./qwen-27b.nix { };
  qwen-35b-a3b = pkgs.homa.callPackage ./qwen-35b-a3b.nix { };
  qwen-flash = pkgs.homa.callPackage ./qwen-flash.nix { };
  models-preset = qwen-27b.presets // qwen-35b-a3b.presets // qwen-flash.presets;
in
{
  inherit (common) qwen-thinking-params qwen-pi-params;
  inherit models-preset;
  pi = pkgs.homa.mkPiModelsFromPreset models-preset (qwen-27b.pi // qwen-35b-a3b.pi // qwen-flash.pi);
}
