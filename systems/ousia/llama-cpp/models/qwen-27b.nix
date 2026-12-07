{ pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };
  model = pkgs.homa.fetchHuggingFaceModel {
    repo = "unsloth/Qwen3.8-27B-GGUF";
    version = "ce331efc48d5722b4b8041f72793e530eae18d9b";
    files = [
      {
        file = "Qwen3.8-27B-UD-Q6_K.gguf";
        hash = "sha256-bKxV+HYBXW1LlLFlbSP3n0JKybWDZSrt8GM9uhFldqg=";
      }
      {
        file = "mmproj-BF16.gguf";
        hash = "sha256-g+5PTyBfpRQWF3jEHfHqFBRPqg9xNRCJO2PCOV9cLVM=";
      }
    ];
  };
  params = common.qwen-thinking-params // {
    mmproj = "${model}/mmproj-BF16.gguf";
    ag = true;
    dev = "ROCm0,CUDA0";
    sm = "tensor";
    jinja = true;
    ngl = 999;
    np = 4;
    kvu = true;
    spec-type = "draft-mtp,ngram-mod";
    spec-draft-n-max = 2;
    threads = 12;
    b = 2048;
    ub = 512;
    image-min-tokens = 1024;
  };
in
{
  presets = {
    "Qwen/Qwen3.8-27B" = params // {
      m = "${model}/Qwen3.8-27B-UD-Q6_K.gguf";
      c = 163840;
      ctk = "f16";
      ctv = "f16";
      ts = "2.8,1";
      no-mmproj-offload = true;
    };
    "Qwen/Qwen3.8-27B-Vision" = params // {
      m = "${model}/Qwen3.8-27B-UD-Q6_K.gguf";
      c = 139264;
      ctk = "f16";
      ctv = "f16";
      ts = "2.3,1";
      mmdev = "ROCm0";
    };
  };
  pi = {
    "Qwen/Qwen3.8-27B" = common.qwen-pi-params // {
      name = "Qwen3.8-27B (Q6_K)";
    };
    "Qwen/Qwen3.8-27B-Vision" = common.qwen-pi-params // {
      name = "Qwen3.8-27B (Q6_K, offloaded vision)";
    };
  };
}
