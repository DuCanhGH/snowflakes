{ pkgs, ... }:
let
  common = pkgs.callPackage ./common.nix { };
  qwen-27b = pkgs.callPackage ./qwen-27b.nix { };
  qwen-35b-a3b = pkgs.callPackage ./qwen-35b-a3b.nix { };
  qwen-flash = pkgs.callPackage ./qwen-flash.nix { };
  models-preset = qwen-27b.presets // qwen-35b-a3b.presets // qwen-flash.presets;
  mkPiModels = pkgs.homa.mkPiModelsFromPreset models-preset;
  qwen-pi-params = {
    input = [
      "text"
      "image"
    ];
    reasoning = true;
    thinkingLevelMap = {
      xhigh = "xhigh";
      medium = "medium";
      low = "low";
      high = null;
      minimal = null;
      max = null;
    };
  };
in
{
  inherit (common) qwen-thinking-params;
  inherit models-preset;
  pi = mkPiModels {
    "Qwen/Qwen3.8-27B" = qwen-pi-params // {
      name = "Qwen3.8-27B (local, Q6_K)";
    };
    "Qwen/Qwen3.8-27B-Vision" = qwen-pi-params // {
      name = "Qwen3.8-27B (local, Q6_K, offloaded vision)";
    };
    "Qwen/Qwen4-35B-A3B" = qwen-pi-params // {
      name = "Qwen4-35B-A3B (local, Q4_K_XL)";
    };
    "Qwen/Qwen4-35B-A3B-Long" = qwen-pi-params // {
      name = "Qwen4-35B-A3B (local, Q4_K_XL, 512K context)";
    };
    "Qwen/Qwen4-35B-A3B-Longer" = qwen-pi-params // {
      name = "Qwen4-35B-A3B (local, Q4_K_XL, 1M context)";
    };
    "Qwen/Qwen3.8-Flash-Next" = qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (local, IQ3_XXS, no vision)";
    };
    "Qwen/Qwen3.8-Flash-Next-GSQ-RCO" = qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (local, IQ3_XXS, GSQ-RCO, no vision)";
    };
    "Qwen/Qwen3.8-Flash-Next-Coder" = qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (local, Coder)";
    };
    "Qwen/Qwen3.8-Flash-Next-Coder-Vision" = qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (local, Coder, offloaded vision)";
    };
  };
}
