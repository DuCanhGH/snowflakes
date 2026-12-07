{ pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };
  model = pkgs.homa.fetchHuggingFaceModel {
    repo = "unsloth/Qwen4-35B-A3B-GGUF";
    version = "400b9113d44de8dfb8541a690aebbeaf8f597d3b";
    files = [
      {
        file = "UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
        hash = "sha256-339pnbkvSVDsggyJkl60DZEupqTD8DiGELN//oqUIeY=";
      }
      {
        file = "engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
        version = "baa46a43ed24a6d0a8f058087cab2cae7f4e84cd";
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
      c = 307200;
      ctk = "f16";
      ctv = "f16";
      ub = 256;
      spec-draft-n-ubatch = 16;
      ts = "2.7,1";
    };
    "Qwen/Qwen4-35B-A3B-Vision" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      c = 278528;
      ctk = "f16";
      ctv = "f16";
      ub = 256;
      spec-draft-n-ubatch = 16;
      np = 1;
      ts = "2.7,1";
      mmdev = "ROCm0";
    };

    "Qwen/Qwen4-35B-A3B-Greyhound" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      no-mmproj-offload = true;
      c = 434176;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      ub = 256;
      spec-draft-n-ubatch = 16;
      ts = "2.7,1";
    };
    "Qwen/Qwen4-35B-A3B-Greyhound-Vision" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      c = 421888;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      ub = 256;
      spec-draft-n-ubatch = 16;
      np = 1;
      ts = "2.7,1";
      mmdev = "ROCm0";
    };

    "Qwen/Qwen4-35B-A3B-Dachshund" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      no-mmproj-offload = true;
      ncmoe = 12;
      c = 524288;
      ctk = "f16";
      ctv = "f16";
      ctkd = "q8_0";
      ctvd = "q8_0";
      ub = 256;
      spec-draft-n-ubatch = 16;
      np = 1;
      ts = "3.1,1";
      moe-cache-mib = 896;
      moe-cache-cpu-share = 0;
    };
    "Qwen/Qwen4-35B-A3B-Dachshund-Vision" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      ncmoe = 12;
      c = 450560;
      ctk = "f16";
      ctv = "f16";
      ctkd = "q8_0";
      ctvd = "q8_0";
      ub = 256;
      spec-draft-n-ubatch = 16;
      np = 1;
      ts = "3.1,1";
      moe-cache-mib = 896;
      moe-cache-cpu-share = 0;
      mmdev = "ROCm0";
    };

    "Qwen/Qwen4-35B-A3B-Bloodhound" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      no-mmproj-offload = true;
      ncmoe = 24;
      c = 950272;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      spec-draft-n-ubatch = 16;
      np = 1;
      b = 512;
      ub = 256;
      ts = "6,1";
      moe-cache-mib = 1152;
      moe-cache-cpu-share = 0.95;
    };
    "Qwen/Qwen4-35B-A3B-Bloodhound-Vision" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      ncmoe = 24;
      c = 839680;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      spec-draft-n-ubatch = 16;
      np = 1;
      b = 512;
      ub = 256;
      ts = "6,1";
      moe-cache-mib = 1152;
      moe-cache-cpu-share = 0.95;
      mmdev = "ROCm0";
    };
  };
  pi = {
    "Qwen/Qwen4-35B-A3B" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 307K context)";
    };
    "Qwen/Qwen4-35B-A3B-Vision" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 278K context, offloaded vision)";
    };
    "Qwen/Qwen4-35B-A3B-Greyhound" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 434K context, Q8 KV)";
    };
    "Qwen/Qwen4-35B-A3B-Greyhound-Vision" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 422K context, Q8 KV, offloaded vision)";
    };
    "Qwen/Qwen4-35B-A3B-Dachshund" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 524K context)";
    };
    "Qwen/Qwen4-35B-A3B-Dachshund-Vision" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 450K context, offloaded vision)";
    };
    "Qwen/Qwen4-35B-A3B-Bloodhound" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 950K context)";
    };
    "Qwen/Qwen4-35B-A3B-Bloodhound-Vision" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 840K context, offloaded vision)";
    };
  };
}
