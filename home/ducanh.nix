{
  inputs,
  config,
  pkgs,
  ...
}:
let
  agenix-public-key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDX9GXpxfnALHa8pO7G/FPJp+rHACXzaG6HQ11lOk+2/ ngoducanh2912@gmail.com";
  ssh-public-key = "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBE6mW8koqefQ6qona9VtfBpMIRO0Km81odUo9ZO417BDaZq7N/kr0AI20DLjeUY16h/2fjNhR9DyVHhzpSMW5MifhwTFlWARIPb6hdJ3leMBJpGsa2YOBLJiMwQl/tlZ3g== ngoducanh2912@gmail.com";
  neovim = pkgs.homa.callPackage ../modules/neovim { };
in
{
  imports = [
    inputs.agenix.homeManagerModules.default
  ];
  home = {
    username = "ducanh";
    file = {
      ".ssh/agenix.pub" = {
        text = agenix-public-key;
      };
      ".ssh/id_ecdsa.pub" = {
        text = ssh-public-key;
      };
    };
    packages = [ neovim ];
    stateVersion = "24.11";
  };
  age = {
    identityPaths = [ "${config.home.homeDirectory}/.ssh/agenix" ];
    secrets = {
      ssh_ecdsa = {
        file = "${inputs.secrets}/ssh_ecdsa.age";
        path = "${config.home.homeDirectory}/.ssh/id_ecdsa";
      };
      gpg_DFD8DA = {
        file = "${inputs.secrets}/gpg_DFD8DA.age";
        path = "${config.home.homeDirectory}/.gnupg/DFD8DA4152EDBB37.key";
      };
    };
  };
  programs.fish.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    silent = true;
  };
  programs.git = {
    enable = true;
    signing = {
      format = "openpgp";
      signByDefault = true;
      key = "DFD8DA4152EDBB37";
    };
    includes = [
      {
        condition = "gitdir:~/Documents/github/";
        contents.user.name = "DuCanhGH";
      }
      {
        condition = "gitdir:~/Documents/gitgud/";
        contents.user.name = "rustussy";
      }
    ];
    settings = {
      user = {
        name = "DuCanhGH";
        email = "ngoducanh2912@gmail.com";
      };
      credential."https://github.com" = {
        helper = "!${pkgs.gh}/bin/gh auth git-credential";
      };
      credential."https://gist.github.com" = {
        helper = "!${pkgs.gh}/bin/gh auth git-credential";
      };
      push.autoSetupRemote = true;
      core.editor = "vim";
      filter."lfs" = {
        process = "git-lfs filter-process";
        required = true;
        clean = "git-lfs clean -- %f";
        smudge = "git-lfs smudge -- %f";
      };
      http.postBuffer = 157286400;
      init.defaultBranch = "main";
    };
  };
}
