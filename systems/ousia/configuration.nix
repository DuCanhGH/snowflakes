# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  llama-cpp = pkgs.homa.callPackage ./llama-cpp/package.nix { };
  llama-models = pkgs.homa.callPackage ./llama-cpp/models { };
  llama-misc = pkgs.homa.callPackage ../../modules/nixos/llama.nix { };
in
{
  imports = [
    ../../modules/nixos
    ./hardware-configuration.nix
  ];

  time.timeZone = "America/Indianapolis";

  boot = {
    loader.systemd-boot.enable = lib.mkForce false;
    loader.systemd-boot.consoleMode = lib.mkDefault "max";
    loader.efi.canTouchEfiVariables = true;
    loader.efi.efiSysMountPoint = "/boot";
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
    kernelPackages = pkgs.linuxPackages_testing;
    # We keep ~20 GiB of Qwen3.8 Flash Next's MoE experts in anonymous RAM.
    # Swapping them causes a significant drop in performance; setting
    # swappiness low makes the kernel prefer dropping the lazily-read
    # n-gram table way more.
    kernel.sysctl."vm.swappiness" = 10;
  };

  fileSystems = {
    "/swap".options = [ "noatime" ];
  };

  swapDevices = [ { device = "/swap/swapfile"; } ];

  networking.hostName = "ousia"; # Define your hostname.

  environment.systemPackages = [
    llama-cpp
  ]
  ++ (with pkgs; [
    rocmPackages.amdsmi
    btop
  ]);

  programs.davinci.enable = true;

  programs.rstudio.enable = true;

  nixpkgs.config.cudaCapabilities = [ "12.0" ];

  systemd.services.llama-cpp = {
    environment = {
      ROCR_VISIBLE_DEVICES = "GPU-d2181b1c3446ee4c";
    };
  };

  services.aero.video-wallpaper.enable = true;

  services.amdgpu.enable = true;

  services.lact = {
    enable = true;
    settings.version = 7;
    settings.daemon = {
      log_level = "info";
      admin_group = "wheel";
      disable_clocks_cleanup = false;
    };
    settings.apply_settings_timer = 5;
    settings.gpus."1002:744C-1002:0E3B-0000:03:00.0" = {
      fan_control_enabled = false;
      pmfw_options.zero_rpm = true;
      performance_level = "auto";
      max_core_clock = 3100;
      max_memory_clock = 1357;
      voltage_offset = -50;
    };
    settings.gpus."10DE:2F04-10DE:205A-0000:0e:00.0" = {
      fan_control_enabled = false;
      power_mizer_mode = "Adaptive";
      gpu_clock_offsets."0" = 300;
      mem_clock_offsets."0" = 1000;
    };
    settings.current_profile = null;
    settings.auto_switch_profiles = false;
  };

  services.llama-cpp = {
    enable = true;
    package = llama-cpp;
    settings.cors-origins = "localhost";
    settings.ui-mcp-proxy = true;
    settings.mcp-servers-config = llama-misc.mcp;
    settings.models-max = 1;
    settings.models-preset =
      (pkgs.formats.ini { }).generate "models-preset.ini"
        llama-models.models-preset;
  };

  services.udev.extraHwdb = ''
    evdev:input:b0003v25A7p2301e0110*
      KEYBOARD_KEY_700e3=space
  '';

  home-manager.users.ducanh = {
    programs.opencode = {
      enable = true;
      package = inputs.nixpkgs-copors.legacyPackages.${pkgs.stdenv.hostPlatform.system}.opencode;
    };
    programs.pi-coding-agent = {
      enable = true;
      models.providers."llama.cpp".models = llama-models.pi;
    };
  };

  hardware.bluetooth.enable = true;

  hardware.amdgpu.overdrive.enable = true;

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
      version = "620.73.04";
      sha256_64bit = "sha256-tfLi1dqENbMlOTBAFbib9+si/grsjNaQW3puip+bjxs=";
      sha256_aarch64 = "sha256-45QZFS3Hs9hN4tKRrfmripADVpZQqksB7pAEZaS+XkA=";
      openSha256 = "sha256-+GPU2bXC/QWZTt0eH3dTvI0bMAta1GCdU2WFI4E4LWE=";
      settingsSha256 = "sha256-Wrv0F7Eo9X/0Xv5DclI9aIe3FcRtbu9okQJuWBjL8es=";
      persistencedSha256 = "sha256-QOndl1q7veD5aB6AfEe0/K2QHR8+ftLsei/aQrUCN3Q=";
    };
    prime = {
      nvidiaBusId = "PCI:1@0:0:0";
      amdgpuBusId = "PCI:13@0:0:0";
    };
  };
}
