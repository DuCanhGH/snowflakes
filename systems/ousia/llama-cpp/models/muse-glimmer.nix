{ pkgs, ... }:
let
  muse-thinking-params = {
    input = [
      "text"
      "image"
    ];
    reasoning = true;
    thinkingLevelMap = {
      xhigh = "xhigh";
      high = "high";
      medium = "medium";
      low = "low";
      minimal = null;
      max = null;
    };
  };
  model = pkgs.homa.fetchHuggingFaceModel {
    repo = "unsloth/Muse-Glimmer-1.5-30B-GGUF";
    version = "e20a9f014730c3155dff0f19b52b611938e9c62b";
    files = [
      {
        file = "Muse-Glimmer-1.5-30B-UD-Q5_K_XL.gguf";
        hash = "sha256-h1QDsrn6h2StYpU7Mj8ZaBQ2HvMGf1DmRfMp8xhpy1Q=";
      }
      {
        file = "dflash-Muse-Glimmer-1.5-30B-Q4_K_M.gguf";
        hash = "sha256-BmF/0iPPqqnO1usG2SamPii5Hz3f6WAd45kzID8OS+k=";
      }
      {
        file = "mmproj-Muse-Glimmer-1.5-30B-Q4_K_M.gguf";
        hash = "sha256-EX1WFV3m5YEZzAXSnsGnqYcMJ0MOxRlkjDMjvTF5pik=";
      }
    ];
  };
  params = {
    md = "${model}/dflash-Muse-Glimmer-1.5-30B-Q4_K_M.gguf";
    mmproj = "${model}/mmproj-Muse-Glimmer-1.5-30B-Q4_K_M.gguf";
    ag = true;
    dev = "ROCm0,CUDA0";
    sm = "layer";
    jinja = true;
    ngl = 999;
    np = 2;
    kvu = true;
    fit = "off";
    spec-type = "draft-dflash";
    spec-draft-n-max = 15;
    spec-draft-n-ubatch = 16;
    threads = 8;
    b = 2048;
    ub = 512;
    fa = "on";
    ctk = "f16";
    ctv = "f16";
    temp = 1.0;
    top-p = 0.95;
    top-k = 64;
    reasoning-preserve = true;
  };
in
{
  presets = {
    "Meta/Muse-Glimmer-1.5" = params // {
      m = "${model}/Muse-Glimmer-1.5-30B-UD-Q5_K_XL.gguf";
      c = 866560;
      ts = "35,17";
      no-mmproj-offload = true;
      ot = "blk\\.36\\.ffn_down\\.weight=ROCm0,blk\\.36\\.attn_gate\\.weight=ROCm0,blk\\.36\\.ffn_gate\\.weight=ROCm0,blk\\.37\\.attn_gate\\.weight=ROCm0,blk\\.37\\.attn_output\\.weight=ROCm0,blk\\.3[0-5]\\.attn_(k|v)\\.weight=CUDA0,blk\\.29\\.attn_(k|v)\\.weight=CUDA0";
      otd = "blk\\.0\\..*=CUDA0";
    };
    "Meta/Muse-Glimmer-1.5-Vision" = params // {
      m = "${model}/Muse-Glimmer-1.5-30B-UD-Q5_K_XL.gguf";
      c = 740608;
      ts = "35,17";
      mmdev = "ROCm0";
      ot = "blk\\.35\\.ffn_(gate|up|down)\\.weight=CUDA0,blk\\.34\\.ffn_down\\.weight=CUDA0,blk\\.8\\.attn_(k|v)\\.weight=CUDA0";
      otd = "blk\\.0\\..*=CUDA0";
    };
  };
  pi = {
    "Meta/Muse-Glimmer-1.5" = muse-thinking-params // {
      name = "Muse Glimmer 1.5 (Q5_K_XL)";
    };
    "Meta/Muse-Glimmer-1.5-Vision" = muse-thinking-params // {
      name = "Muse Glimmer 1.5 (Q5_K_XL, offloaded vision)";
    };
  };
}
