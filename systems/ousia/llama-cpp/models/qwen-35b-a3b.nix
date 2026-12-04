{ pkgs, ... }:
let
  common = pkgs.callPackage ./common.nix { };
  model = pkgs.homa.fetchHuggingFaceModel {
    repo = "unsloth/Qwen4-35B-A3B-GGUF";
    version = "baa46a43ed24a6d0a8f058087cab2cae7f4e84cd";
    files = [
      {
        file = "UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
        hash = "sha256-xwzjkcGmu0ZIN+UsXFZIKSy0i3qzj7AbIjjtBna5fLg=";
      }
      {
        file = "engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
        hash = "sha256-DW/a4r8G2z3AJ1zDB/FHsrT3TQwUBvInE6buRc5OMew=";
      }
      {
        file = "mmproj-BF16.gguf";
        hash = "sha256-2zzO9ydJMnK9M4yoej4YbKr1/kQhGN4cVh9+B6wVpw4=";
      }
    ];
  };
  params = common.qwen-thinking-params // {
    mmproj = "${model}/mmproj-BF16.gguf";
    ncmoe = 0;
    ot = "per_layer_token_embd\\.weight=CPU";
    lm = "none";
    lzm = "on";
    ag = true;
    dev = "ROCm0,CUDA0";
    sm = "layer";
    jinja = true;
    ngl = 999;
    np = 4;
    kvu = true;
    fit = "off";
    spec-type = "draft-mtp";
    spec-draft-n-max = 1;
    threads = 12;
    b = 2048;
    ub = 512;
    image-min-tokens = 1024;
  };
in
{
  presets = {
    "Qwen/Qwen4-35B-A3B" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      no-mmproj-offload = true;
      c = 204800;
      ctk = "f16";
      ctv = "f16";
      ts = "2.7,1";
    };
    "Qwen/Qwen4-35B-A3B-Long" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      no-mmproj-offload = true;
      ncmoe = 17;
      c = 524288;
      ctk = "f16";
      ctv = "f16";
      ctkd = "q8_0";
      ctvd = "q8_0";
      spec-draft-n-ubatch = 16;
      np = 1;
      ts = "3.3,1";
      moe-cache-mib = 1024;
      moe-cache-cpu-share = 0.5;
    };
    "Qwen/Qwen4-35B-A3B-Longer" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      no-mmproj-offload = true;
      ncmoe = 22;
      c = 950272;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      spec-draft-n-max = 1;
      spec-draft-n-ubatch = 16;
      np = 1;
      b = 512;
      ub = 256;
      ts = "5.5,1";
      moe-cache-mib = 512;
      moe-cache-cpu-share = 0.5;
    };
  };
}
