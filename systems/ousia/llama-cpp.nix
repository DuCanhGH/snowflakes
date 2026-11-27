{
  config,
  lib,
  pkgs,
  ...
}:
(pkgs.llama-cpp.override {
  cudaSupport = true;
  rocmSupport = true;
  rocmGpuTargets = [ "gfx1100" ];
  blasSupport = true;
}).overrideAttrs
  (oldAttrs: rec {
    version = "12815";
    src = pkgs.fetchFromGitHub {
      owner = "ggml-org";
      repo = "llama.cpp";
      tag = "b${version}";
      hash = "sha256-8KLACn0QXUAndRjKPVAm5Fq8yACWRwHRZehK7NLyIKQ=";
      leaveDotGit = true;
      postFetch = ''
        git -C "$out" rev-parse --short HEAD > $out/COMMIT
        find "$out" -name .git -print0 | xargs -0 rm -rf
      '';
    };
    # Disable tests for now.
    doCheck = false;
    npmRoot = "ui/lib/ui";
    npmDepsHash = "sha256-lKvSNPTG1Mh0Z+zC4yKhS/spZH+oz4BnznwhCqhrREE=";
    # Heterogeneous (CUDA + ROCm) tensor-parallel AllReduce: drive the
    # foreign rank through its own backend API instead of raw CUDA calls.
    # The second patch lets a shared MTP head borrow token_embd/output from the
    # target model through ctx_other.
    # The third enables the sparse (top-k masked) flash attention of the Qwen
    # Flash-Next QSA layers on RDNA3/4 via the (4, 4) MMA tile; without it those
    # layers run dense over the full KV cache on gfx1100, and decode slows down
    # linearly with context.
    patches = [
      ./patches/allreduce-hetero.patch
      ./patches/mtp-shared-embd.patch
      ./patches/rdna-sparse-fa.patch
    ];
    env = {
      CCACHE_COMPRESS = 1;
      CCACHE_DIR = config.programs.ccache.cacheDir;
      CCACHE_UMASK = "007";
      CCACHE_SLOPPINESS = "random_seed,time_macros";
    };
    nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [
      pkgs.ccache
    ];
    cmakeFlags = (oldAttrs.cmakeFlags or [ ]) ++ [
      (lib.cmakeBool "GGML_CCACHE" false)
      (lib.cmakeBool "BUILD_SHARED_LIBS" true)
      (lib.cmakeFeature "CMAKE_C_COMPILER_LAUNCHER" "ccache")
      (lib.cmakeFeature "CMAKE_CXX_COMPILER_LAUNCHER" "ccache")
      (lib.cmakeFeature "CMAKE_CUDA_COMPILER_LAUNCHER" "ccache")
      (lib.cmakeFeature "CMAKE_HIP_COMPILER_LAUNCHER" "ccache")
    ];
    # TODO: remove when nixos-unstable updates llama.cpp to v0.1.0.
    buildInputs = oldAttrs.buildInputs ++ [
      pkgs.cudaPackages.cuda_nvml_dev
    ];
    preConfigure = ''
      substituteInPlace ui/lib/ui/package.json --replace-fail " && publint" ""
      ${oldAttrs.preConfigure or ""}
    '';
  })
