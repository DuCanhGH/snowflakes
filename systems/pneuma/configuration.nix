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
  basalt = pkgs.homa.callPackage ./basalt/package.nix { };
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

  environment.systemPackages = [ basalt ];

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

  services.udev.extraHwdb = ''
    evdev:input:b0003v0B05p19B6e0110*
      KEYBOARD_KEY_700e2=space
      KEYBOARD_KEY_7002c=leftalt
  '';

  home-manager.users.ducanh = {
    programs.opencode.enable = true;
    programs.pi-coding-agent = {
      enable = true;
    };
  };

  hardware.bluetooth.enable = true;

  hardware.nvidia.prime = {
    amdgpuBusId = "PCI:0@65:00:0";
    nvidiaBusId = "PCI:0@01:0:0";
  };
}
