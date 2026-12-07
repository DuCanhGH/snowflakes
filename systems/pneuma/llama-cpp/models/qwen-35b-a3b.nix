{ pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };
  model = pkgs.homa.fetchHuggingFaceModel {
    repo = "ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF";
    version = "59927ab1c064e8e822557d052bc92023ec7e26c3";
    files = [
      {
        file = "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
        hash = "sha256-GH9XNv27blqURqw7hPPxYaXAMfsp69DUE9YrftPVRX0=";
      }
      {
        file = "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00002-of-00002.gguf";
        sourceFile = "ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf";
        hash = "sha256-U3+scz3TAyAtTRPlF/0n6wcmtOZFKkWuZUD6XbBnug4=";
      }
      {
        file = "mmproj-Qwen4-35B-A3B-BF16.gguf";
        hash = "sha256-k9JtsckF6n/gY1zYX/diLEd7lNxdb74/mSahStEj1po=";
      }
    ];
  };
  params = common.qwen-thinking-params // {
    mmproj = "${model}/mmproj-Qwen4-35B-A3B-BF16.gguf";
    ot = "per_layer_token_embd\\.weight=CPU";
    # `mmap` is better according to DSV4.1F; `none`
    # apparently exhausts available memory.
    lm = "mmap";
    lzm = "on";
    ag = true;
    jinja = true;
    ngl = 999;
    np = 1;
    kvu = true;
    fit = "off";
    threads = 6;
    threads-batch = 12;
    batch-size = 2048;
    ubatch-size = 256;
    image-min-tokens = 1024;
  };
in
{
  presets = {
    "Qwen/Qwen4-35B-A3B" = params // {
      m = "${model}/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
      ncmoe = 30;
      c = 114688;
      ctk = "q8_0";
      ctv = "q8_0";
      moe-cache-mib = 640;
      moe-cache-cpu-share = 0.9;
      no-mmproj-offload = true;
    };
    "Qwen/Qwen4-35B-A3B-Vision" = params // {
      m = "${model}/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
      ncmoe = 32;
      c = 98304;
      ctk = "q8_0";
      ctv = "q8_0";
      mmdev = "CUDA0";
    };
  };
  pi = {
    "Qwen/Qwen4-35B-A3B" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (IQ3_XXS, 112K context, CPU vision)";
    };
    "Qwen/Qwen4-35B-A3B-Vision" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (IQ3_XXS, 96K context, offloaded vision)";
    };
  };
}
