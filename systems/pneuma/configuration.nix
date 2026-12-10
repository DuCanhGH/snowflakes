# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  inputs,
  pkgs,
  lib,
  config,
  repoPath,
  ...
}:
let
  llama-cpp = pkgs.homa.callPackage ./llama-cpp/package.nix { };
  llama-models = pkgs.homa.callPackage ./llama-cpp/models { };
  llama-misc = pkgs.homa.callPackage "${repoPath}/modules/nixos/llama.nix" { };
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
    loader.systemd-boot.xbootldrMountPoint = "/boot";
    loader.efi.canTouchEfiVariables = true;
    loader.efi.efiSysMountPoint = "/efi";
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
  };

  fileSystems = {
    "/efi/EFI/Linux" = {
      device = "/boot/EFI/Linux";
      fsType = "vfat";
      options = [ "bind" ];
    };
    "/efi/EFI/nixos" = {
      device = "/boot/EFI/nixos";
      fsType = "vfat";
      options = [ "bind" ];
    };
    "/swap".options = [ "noatime" ];
  };

  networking.hostName = "pneuma"; # Define your hostname.

  environment.systemPackages = [ llama-cpp ];

  nixpkgs.config.cudaCapabilities = [ "8.9" ];

  services.aero = {
    plymouth.delay = 5;
    video-wallpaper.enable = true;
  };

  services.asusd.enable = true;

  services.amdgpu.enable = true;

  services.cardwired = {
    enable = true;
    settings = {
      battery_auto_switch = true;
      battery_auto_switch_mode = "integrated";
      external_display_auto_switch = true;
    };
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
    evdev:input:b0003v0B05p19B6e0110*
      KEYBOARD_KEY_700e2=space
      KEYBOARD_KEY_7002c=leftalt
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

  hardware.nvidia.prime = {
    amdgpuBusId = "PCI:0@65:00:0";
    nvidiaBusId = "PCI:0@01:0:0";
  };
}
