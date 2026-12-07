{
  config,
  inputs,
  specialArgs,
}:
final: prev:
let
  pkgs-disco = import inputs.nixpkgs-disco {
    system = prev.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  aero = prev.callPackage ./aero { };
  ccacheWrapper = prev.ccacheWrapper.override {
    extraConfig = ''
      export CCACHE_COMPRESS=1
      export CCACHE_DIR="${config.programs.ccache.cacheDir}"
      export CCACHE_UMASK=007
      export CCACHE_SLOPPINESS=random_seed
      if [ ! -d "$CCACHE_DIR" ]; then
        echo "====="
        echo "Directory '$CCACHE_DIR' does not exist"
        echo "Please create it with:"
        echo "  sudo mkdir -m0770 '$CCACHE_DIR'"
        echo "  sudo chown root:nixbld '$CCACHE_DIR'"
        echo "====="
        exit 1
      fi
      if [ ! -w "$CCACHE_DIR" ]; then
        echo "====="
        echo "Directory '$CCACHE_DIR' is not accessible for user $(whoami)"
        echo "Please verify its access permissions"
        echo "====="
        exit 1
      fi
    '';
  };
  discord = pkgs-disco.discord;
  homa = prev.callPackage ./homa.nix { inherit config specialArgs; };
  repos = {
    inherit (inputs)
      aerothemeplasma
      aero-libplasma
      aero-workspace
      aero-kwin
      aero-smod
      uac-polkit-agent
      plymouth-vista
      plasma-video-wallpaper
      pi-extensions
      ;
    aero-icons = prev.fetchFromGitLab {
      domain = "gitgud.io";
      owner = "aeroshell";
      repo = "atp/aerothemeplasma-icons";
      rev = "0100536bb0fb4b731b6cf776f3bc6dc5d3c74bfc";
      hash = "sha256-5tB52/IYB4oz3Zn3TPcSWLfdCLvYLRqxshbGzZyPHzE=";
    };
    aero-sounds = prev.fetchFromGitLab {
      domain = "gitgud.io";
      owner = "aeroshell";
      repo = "atp/aerothemeplasma-sounds";
      rev = "55d2f5fd15f53cccbbb13388941b930442db1159";
      hash = "sha256-z73owMl2+mAQJKGgjuJAmPIYOYuoVug0nWZ3WqWY0DY=";
    };
  };
  rstudio = inputs.nixpkgs-copors.legacyPackages.${prev.stdenv.hostPlatform.system}.rstudio;
}
