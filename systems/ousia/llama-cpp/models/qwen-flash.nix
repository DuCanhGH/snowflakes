{ pkgs, ... }:
let
  common = pkgs.homa.callPackage ./common.nix { };
  model = pkgs.homa.fetchHuggingFaceModel {
    repo = "unsloth/Qwen3.8-Flash-Next-GGUF";
    version = "d96201194f103c906994f283f504209dc8d2a10c";
    scripts = final-scripts: {
      set-split = {
        file = "engram/set_split.py";
        hash = "sha256-6zvpdh6D7U4y8gBoC2LoXIrV3/xlRFL3eooRtdoaRcU=";
      };
      engram-Q8_0 = {
        file = "engram/Qwen3.8-Flash-Next-engram-Q8_0.gguf_file";
        hash = "sha256-Q3W5JaOr+zhZ9rY02vqrM0PZ4s35s0UiU75GWhI2FCY=";
        postFetch = "${pkgs.python3}/bin/python3 ${final-scripts.set-split} $downloadedFile 4 4";
      };
    };
    files = { scripts, ... }: [
      {
        file = "UD-IQ3_XXS/Qwen3.8-Flash-Next-UD-IQ3_XXS-00001-of-00004.gguf";
        hash = "sha256-nVZEs3H/rJIUJ8gCHMckLauOO6N9e0jR55/jdw+/mRU=";
      }
      {
        file = "UD-IQ3_XXS/Qwen3.8-Flash-Next-UD-IQ3_XXS-00002-of-00004.gguf";
        hash = "sha256-qsr/O9uQMsLDvkKBZ5MICXNfZdPPsgTroH2F5CHn3fQ=";
      }
      {
        file = "UD-IQ3_XXS/Qwen3.8-Flash-Next-UD-IQ3_XXS-00003-of-00004.gguf";
        hash = "sha256-748U55CrRxs2PxRtXoZk7vuvA+V3bzF6H7lqK8dwewc=";
      }
      {
        file = "UD-IQ3_XXS/Qwen3.8-Flash-Next-UD-IQ3_XXS-00004-of-00004.gguf";
        sourceFile = scripts.engram-Q8_0;
      }
      # Q4_K_M accepts ~2% fewer drafts than Q8_0 but is 1.3 GiB
      # smaller, allowing for decent context alongside MTP.
      {
        file = "MTP/mtp-Qwen3.8-Flash-Next-shared-Q4_K_M.gguf";
        hash = "sha256-9SGGip4UNxi+9RN3L24E2WQlUeNizyQ5Y20qvb0Unfw=";
      }
      {
        file = "mmproj-BF16.gguf";
        hash = "sha256-LniPjFEdgJPHtDy4ey/X4UIoNAMYBX+PsgyG3y7+I1U=";
      }
      {
        file = "engram/engram-Q8_0-2-2.gguf";
        sourceFile = pkgs.runCommand "engram-Q8_0-2-2" { } ''
          cp --reflink=always ${scripts.engram-Q8_0} $out
          chmod u+w $out
          ${pkgs.python3}/bin/python3 ${scripts.set-split} $out 2 2
        '';
      }
    ];
  };
  model-gsq-rco = pkgs.homa.fetchHuggingFaceModel {
    repo = "ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-GGUF";
    version = "ed59f92082b1e93c0e96d60a8b11aab089b52f09";
    files = [
      {
        file = "IQ3_XXS/Qwen3.8-Flash-Next-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
        hash = "sha256-IZ6pKZAN+p7wkfOqRz/bpodLZfyzZSbX2FGsnpWFbRU=";
      }
      {
        file = "IQ3_XXS/Qwen3.8-Flash-Next-GSQ-RCO-IQ3_XXS-00002-of-00002.gguf";
        sourceFile = "${model}/engram/engram-Q8_0-2-2.gguf";
      }
    ];
  };
  model-coder = pkgs.homa.fetchHuggingFaceModel {
    repo = "ISTA-DASLab/Qwen3.8-Flash-Next-GSQ-RCO-Coder-GGUF";
    version = "bba88856f8c3c0c9e40e45f82d05e228b814ac43";
    files = [
      {
        file = "IQ1_M/Qwen3.8-Flash-Next-GSQ-RCO-IQ1_M-00001-of-00002.gguf";
        hash = "sha256-v6NkTbSt//By/JRsIJlPKQnSz4mHnYP4CkyBHUAWwhE=";
      }
      {
        file = "IQ1_M/Qwen3.8-Flash-Next-GSQ-RCO-IQ1_M-00002-of-00002.gguf";
        sourceFile = "${model}/engram/engram-Q8_0-2-2.gguf";
      }
    ];
  };
  params = common.qwen-thinking-params // {
    dev = "ROCm0,CUDA0";
    ngl = 999;
    b = 2048;
    ub = 512;
    t = 12;
    np = 1;
    fit = "off";
    jinja = true;
    ag = true;
    image-min-tokens = 1024;
  };
  params-coder = params // {
    m = "${model-coder}/IQ1_M/Qwen3.8-Flash-Next-GSQ-RCO-IQ1_M-00001-of-00002.gguf";
    md = "${model}/MTP/mtp-Qwen3.8-Flash-Next-shared-Q4_K_M.gguf";
    mm = "${model}/mmproj-BF16.gguf";
    ncmoe = 0;
    # ^ matters; without it, every blk.N.attn_output.weight also matches.
    ot = "per_layer_token_embd\\.weight=CPU,^output\\.weight=ROCm0";
    lm = "none";
    lzm = "on";
    sm = "layer";
    ts = "2.55,1";
    spec-type = "draft-mtp";
    spec-draft-n-max = 3;
    devd = "CUDA0";
    spec-draft-n-ubatch = 16;
    spec-draft-sampling = "probabilistic";
    ctkd = "q8_0";
    ctvd = "q8_0";
  };
in
{
  presets = {
    "Qwen/Qwen3.8-Flash-Next" = params // {
      m = "${model}/UD-IQ3_XXS/Qwen3.8-Flash-Next-UD-IQ3_XXS-00001-of-00004.gguf";
      # The model is ~85 GiB: ~56 GiB of main weights plus a 28.8 GiB
      # per-layer n-gram table. VRAM (24 GiB + 12 GiB) is only 36 GiB,
      # so ~23 layers of routed experts (~22 GiB) have to stay in system
      # RAM to leave room for KV cache.
      ncmoe = 23;
      # Keep the 28.8 GiB n-gram table out of VRAM and read only the rows
      # each token needs, straight from the read-only mmap'd shard.
      ot = "per_layer_token_embd\\.weight=CPU,output\\.weight=ROCm0";
      lm = "none";
      lzm = "on";
      c = 131072;
      ctk = "q8_0";
      ctv = "q8_0";
      # Layer split beats tensor split with MoE cache.
      sm = "layer";
      ts = "3.85,1";
      moe-cache-mib = 1408;
      moe-cache-cpu-share = 0.8;
    };
    "Qwen/Qwen3.8-Flash-Next-GSQ-RCO" = params // {
      m = "${model-gsq-rco}/IQ3_XXS/Qwen3.8-Flash-Next-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf";
      # ~44 GiB of main weights (the 54.4 GiB n-gram table is the second shard),
      # so fewer expert layers have to stay in system RAM than UD-IQ3_XXS.
      ncmoe = 20;
      ot = "per_layer_token_embd\\.weight=CPU,output\\.weight=ROCm0";
      lm = "none";
      lzm = "on";
      c = 131072;
      ctk = "q8_0";
      ctv = "q8_0";
      sm = "layer";
      ts = "3.45,1";
      moe-cache-mib = 1280;
      moe-cache-cpu-share = 0.8;
    };
    # IQ1_M is only ~27.6 GiB of main weights (256 experts after RCO
    # pruning), so all 48 layers and every expert fit in the 36 GiB of VRAM.
    # With no host experts the MoE cache is not needed.
    "Qwen/Qwen3.8-Flash-Next-Coder" = params-coder // {
      c = 163840;
      ctk = "q8_0";
      ctv = "q8_0";
      no-mmproj-offload = true;
    };
    # Vision variant offloads the BF16 projector to CUDA0 (~1.6 GiB), leaving
    # insufficient VRAM for the full MTP head. Offloading draft FFN back to GPU costs
    # ~28% context for ~10% faster decoding. ts=2.55,1 is the largest possible split.
    "Qwen/Qwen3.8-Flash-Next-Coder-Vision" = params-coder // {
      c = 147456;
      ctk = "q8_0";
      ctv = "q8_0";
      otd = "blk\\.48\\.ffn_(down|gate)_exps\\.weight=CPU";
      mmdev = "CUDA0";
    };
  };
  pi = {
    "Qwen/Qwen3.8-Flash-Next" = common.qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (IQ3_XXS, no vision)";
    };
    "Qwen/Qwen3.8-Flash-Next-GSQ-RCO" = common.qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (IQ3_XXS, GSQ-RCO, no vision)";
    };
    "Qwen/Qwen3.8-Flash-Next-Coder" = common.qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (Coder)";
    };
    "Qwen/Qwen3.8-Flash-Next-Coder-Vision" = common.qwen-pi-params // {
      name = "Qwen3.8-Flash-Next (Coder, offloaded vision)";
    };
  };
}
