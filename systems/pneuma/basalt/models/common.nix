{ ... }:
{
  qwen-thinking-params = {
    temperature = 1.0;
    top-p = 0.95;
    top-k = 20;
    min-p = 0.0;
    presence-penalty = 0.0;
    repetition-penalty = 1.0;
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
      medium = null;
      low = "low";
      minimal = null;
      max = null;
    };
  };
}
