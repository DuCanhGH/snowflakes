{ pkgs, ... }:
let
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
in
{
  presets = {
    "Meta/Muse-Glimmer-1.5" = {
      m = "${model}/Muse-Glimmer-1.5-30B-UD-Q5_K_XL.gguf";
      md = "${model}/dflash-Muse-Glimmer-1.5-30B-Q4_K_M.gguf";
      mmproj = "${model}/mmproj-Muse-Glimmer-1.5-30B-Q4_K_M.gguf";
      ag = true;
      sm = "layer";
      ts = "12,8";
      jinja = true;
      ngl = 999;
      c = 131072;
      np = 4;
      spec-type = "draft-dflash";
      spec-draft-n-max = 15;
      kvu = true;
      ctk = "q8_0";
      ctv = "q8_0";
      threads = 8;
      batch-size = 512;
      ubatch-size = 512;
      temp = 1.0;
      top-p = 0.95;
      top-k = 64;
      reasoning-preserve = true;
    };
  };
  pi = {
    "Meta/Muse-Glimmer-1.5" = {
      name = "Muse Glimmer 1.5 (Q5_K_XL)";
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
  };
}
