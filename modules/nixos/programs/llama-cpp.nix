{
  config,
  lib,
  pkgs,
  ...
}:
args@{
  extraPatches ? [ ],
  extraCMakeFlags ? [ ],
  ...
}:
(pkgs.llama-cpp.override (
  builtins.removeAttrs args [
    "extraPatches"
    "extraCMakeFlags"
  ]
)).overrideAttrs
  (
    finalAttrs: oldAttrs: {
      version = "13045";
      src = pkgs.fetchFromGitHub {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "b${finalAttrs.version}";
        hash = "sha256-Fj6T5YKJJeyg0fmXnmOSZSqSbtHjuP4rfuPprV+15W8=";
      };
      doCheck = false;
      npmRoot = "ui/apps/chat";
      npmDepsHash = "sha256-ogXf1Ay3TnCLbkMcXVHdZhxL3PzJdlMT+RyXpcy/Qrw=";
      patches = (oldAttrs.patches or [ ]) ++ extraPatches;
      env = (oldAttrs.env or { }) // {
        CCACHE_COMPRESS = "1";
        CCACHE_DIR = config.programs.ccache.cacheDir;
        CCACHE_UMASK = "007";
        CCACHE_SLOPPINESS = "random_seed,time_macros";
      };
      nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [
        pkgs.ccache
      ];
      cmakeFlags =
        (oldAttrs.cmakeFlags or [ ])
        ++ [
          (lib.cmakeBool "GGML_CCACHE" false)
          (lib.cmakeBool "BUILD_SHARED_LIBS" true)
          (lib.cmakeFeature "CMAKE_C_COMPILER_LAUNCHER" "ccache")
          (lib.cmakeFeature "CMAKE_CXX_COMPILER_LAUNCHER" "ccache")
          (lib.cmakeFeature "CMAKE_CUDA_COMPILER_LAUNCHER" "ccache")
          (lib.cmakeFeature "CMAKE_HIP_COMPILER_LAUNCHER" "ccache")
        ]
        ++ extraCMakeFlags;
    }
  )
