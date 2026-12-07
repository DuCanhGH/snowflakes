{ pkgs, repoPath, ... }:
(pkgs.homa.callPackage "${repoPath}/modules/nixos/programs/llama-cpp.nix" { } {
  cudaSupport = true;
  blasSupport = true;
})
