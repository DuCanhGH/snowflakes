{ lib, pkgs, repoPath, ... }:
(pkgs.homa.callPackage "${repoPath}/modules/nixos/programs/llama-cpp.nix" { } {
  cudaSupport = true;
  rocmSupport = true;
  rocmGpuTargets = [ "gfx1100" ];
  blasSupport = true;
  # Heterogeneous (CUDA + ROCm) tensor-parallel AllReduce: drive the
  # foreign rank through its own backend API instead of raw CUDA calls.
  # The second patch lets a shared MTP head borrow token_embd/output from the
  # target model through ctx_other.
  # The third enables the sparse (top-k masked) flash attention of the Qwen
  # Flash-Next QSA layers on RDNA3/4 via the (4, 4) MMA tile; without it those
  # layers run dense over the full KV cache on gfx1100, and decode slows down
  # linearly with context.
  # The fourth retries hipMalloc if hipErrorOutOfMemory occurs while a
  # delayed hipFree worker thread finishes releasing a just-freed buffer.
  extraPatches = [
    ./patches/allreduce-hetero.patch
    ./patches/mtp-shared-embd.patch
    ./patches/rdna-sparse-fa.patch
    ./patches/hip-deferred-free.patch
  ];
})
