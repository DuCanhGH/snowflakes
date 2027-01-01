{ pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };

  # TODO: Replace with reproducible `fetchHuggingFaceModel` derivation.
  model = "/run/media/ducanh/Local Disk/Backup/qwen/Qwen4-35B-A3B-IQ3_S.basalt";

  params = common.qwen-thinking-params // {
    max-context = 131072;
    kv = "int8";
    vram-reserve-mib = 128;
    drafter = "dflash2";
    spec = 8;
    suffix-draft = 3;
    ple-io = "direct";
    ple-row-cache = 1048576;
    adapt-every = 1;
    adapt-swaps = 96;
    adapt-decay = 0.85;
    checkpoint-pool-mib = 128;
  };
in
{
  presets = {
    "Qwen4-35B-A3B" = params // {
      inherit model;
      vision = "off";
    };
    "Qwen4-35B-A3B-Vision" = params // {
      inherit model;
      vision = "dynamic";
    };
  };
  pi = {
    "Qwen4-35B-A3B" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (IQ3_S, 131K context)";
      input = [ "text" ];
    };
    "Qwen4-35B-A3B-Vision" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (IQ3_S, 131K context, vision)";
    };
  };
}
