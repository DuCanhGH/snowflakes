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
    ];
  };
  params = common.qwen-thinking-params // {
    ot = "per_layer_token_embd\\.weight=CPU";
    lm = "none";
    lzm = "on";
    ag = true;
    jinja = true;
    ngl = 999;
    np = 1;
    kvu = true;
    threads = 6;
    threads-batch = 12;
    batch-size = 2048;
    ubatch-size = 512;
    image-min-tokens = 1024;
  };
in
{
  presets = {
    "Qwen/Qwen4-35B-A3B" = params // {
      m = "${model}/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
      ncmoe = 26;
      c = 131072;
      ctk = "q8_0";
      ctv = "q8_0";
    };
  };
  pi = {
    "Qwen/Qwen4-35B-A3B" = common.qwen-pi-params // {
      name = "Qwen4-35B-A3B (IQ3_XXS, 131K context)";
    };
  };
}
