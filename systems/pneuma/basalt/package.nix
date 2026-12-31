{
  config,
  lib,
  pkgs,
  ...
}:
(pkgs.basalt-llm.overrideAttrs (
  finalAttrs: oldAttrs: {
    version = "0.12.0";
    subversion = "3";
    src = pkgs.fetchFromGitHub {
      owner = "rustussy";
      repo = "basada";
      tag = "v${finalAttrs.version}-ada.${finalAttrs.subversion}";
      hash = "sha256-B8jTZnRA4GcCLLuToiNvjsirTJtZqSHQ/F7q79WY5fo=";
    };
    env = (oldAttrs.env or { }) // {
      CCACHE_COMPRESS = "1";
      CCACHE_DIR = config.programs.ccache.cacheDir;
      CCACHE_UMASK = "007";
      CCACHE_SLOPPINESS = "random_seed,time_macros";
    };
    nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [
      pkgs.ccache
    ];
    cmakeFlags = (oldAttrs.cmakeFlags or [ ]) ++ [
      (lib.cmakeFeature "BASALT_MODELS" "qwen4exp")
      (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" "89")
      (lib.cmakeFeature "CMAKE_C_COMPILER_LAUNCHER" "ccache")
      (lib.cmakeFeature "CMAKE_CXX_COMPILER_LAUNCHER" "ccache")
      (lib.cmakeFeature "CMAKE_CUDA_COMPILER_LAUNCHER" "ccache")
    ];
    meta = oldAttrs.meta // {
      description = "Local inference engine optimized for NVIDIA Ada Lovelace";
      homepage = "https://github.com/KurrynDev13/Basalt-Ada";
      changelog = "https://github.com/KurrynDev13/Basalt-Ada/releases/tag/${finalAttrs.src.tag}";
    };
  }
))
