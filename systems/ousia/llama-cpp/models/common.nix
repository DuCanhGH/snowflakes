{ ... }:
{
  qwen-thinking-params = {
    fa = "on";
    temp = 1.0;
    top-p = 0.95;
    top-k = 20;
    min-p = 0.0;
    presence-penalty = 0.0;
    repeat-penalty = 1.0;
    reasoning-preserve = true;
  };
  qwen-pi-params = {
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
}
