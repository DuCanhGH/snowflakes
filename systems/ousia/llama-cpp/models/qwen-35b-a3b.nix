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
      c = 316928;
      ctk = "f16";
      ctv = "f16";
      ub = 1200;
      spec-draft-n-ubatch = 16;
      ts = "2.7,1";
      ot = "blk\\.23\\.ffn_gate_exps\\.weight=CUDA0";
    };
    "Qwen/Qwen4-35B-A3B-Vision" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      c = 278528;
      ctk = "f16";
      ctv = "f16";
      ub = 1408;
      spec-draft-n-ubatch = 16;
      np = 1;
      ts = "2.7,1";
      ot = "blk\\.23\\.ffn_gate_exps\\.weight=CUDA0,blk\\.24\\.ffn_(gate|up)_exps\\.weight=CUDA0";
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
      ub = 992;
      spec-draft-n-ubatch = 16;
      ts = "2.7,1";
      ot = "token_embd\\.weight=ROCm0,^output\\.weight=ROCm0,blk\\.24\\.ffn_(gate|up)_exps\\.weight=CUDA0";
    };
    "Qwen/Qwen4-35B-A3B-Greyhound-Vision" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      c = 421888;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      ub = 888;
      spec-draft-n-ubatch = 16;
      np = 1;
      ts = "2.7,1";
      ot = "blk\\.16\\.ffn_gate_exps\\.weight=CUDA0,blk\\.17\\.ffn_gate_exps\\.weight=CUDA0";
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
      moe-cache-mib = 2048;
      moe-cache-cpu-share = 0;
      ot = "blk\\.16\\.ffn_(gate|up|down)_exps\\.weight=CUDA0,blk\\.24\\.ffn_(gate|up|down)_exps\\.weight=CUDA0";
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
      moe-cache-mib = 3140;
      moe-cache-cpu-share = 0;
      ot = "blk\\.24\\.ffn_.*_exps\\.weight=CUDA0,blk\\.25\\.ffn_.*_exps\\.weight=CUDA0,blk\\.26\\.ffn_(gate|up)_exps\\.weight=CUDA0,blk\\.27\\.ffn_gate_exps\\.weight=CUDA0";
      mmdev = "ROCm0";
    };

    "Qwen/Qwen4-35B-A3B-Bloodhound" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      no-mmproj-offload = true;
      ncmoe = 20;
      c = 786432;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      spec-draft-n-ubatch = 16;
      np = 1;
      b = 512;
      ub = 256;
      ts = "6,1";
      moe-cache-mib = 4874;
      moe-cache-cpu-share = 0.95;
      ot = "token_embd\\.weight=CUDA0,blk\\.2[4-8]\\.ffn_.*_exps\\.weight=CUDA0,blk\\.29\\.ffn_gate_exps\\.weight=CUDA0,blk\\.30\\.ffn_gate_exps\\.weight=CUDA0";
    };
    "Qwen/Qwen4-35B-A3B-Bloodhound-Vision" = params // {
      m = "${model}/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
      ple = "${model}/engram/Qwen4-35B-A3B-engram-Q8_0.gguf_file";
      ncmoe = 20;
      c = 724992;
      ctk = "q8_0";
      ctv = "q8_0";
      ctkd = "q8_0";
      ctvd = "q8_0";
      spec-draft-n-ubatch = 16;
      np = 1;
      b = 512;
      ub = 256;
      ts = "6,1";
      moe-cache-mib = 4968;
      moe-cache-cpu-share = 0.95;
      ot = "token_embd\\.weight=CUDA0,blk\\.2[4-8]\\.ffn_.*_exps\\.weight=CUDA0,blk\\.29\\.ffn_(gate|up)_exps\\.weight=CUDA0,blk\\.30\\.ffn_(gate|up)_exps\\.weight=CUDA0";
      mmdev = "ROCm0";
    };
  };
  pi = {
    "Qwen/Qwen4-35B-A3B" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 317K context)";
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
      name = "Qwen4-35B-A3B (Q4_K_XL, 786K context)";
    };
    "Qwen/Qwen4-35B-A3B-Bloodhound-Vision" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (Q4_K_XL, 725K context, offloaded vision)";
    };
  };
}
