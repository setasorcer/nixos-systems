# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./../../modules/core
      inputs.nixos-hardware.nixosModules.framework-16-7040-amd
    ];

  fileSystems."/mnt/503deb8a-29bb-4295-bec4-ae7875d26688" = {
    device = "/dev/disk/by-uuid/503deb8a-29bb-4295-bec4-ae7875d26688";
    fsType = "ext4";
    options = [
      "nofail"
    ];
  };

  desktop = {
    enable = true;
    laptopPPDCycle.enable = true;
    niri.enable = true;
    umbriel.enable = true;
    greeter.noctalia.enable = true;
    games = {
      aagl.enable = true;
      steam.enable = true;
      prismlauncher.enable = true;
      retroarch = {
        enable = true;
        cores = [
          "beetle-psx-hw"
          "dolphin"
          "pcsx2"
          "np2kai"
          "flycast"
          "mupen64plus"
        ];
      };
    };
    virtualisation.qemu.enable = true;
  };

  # Desktop-specific
  programs.bazecor.enable = true;
  environment.systemPackages = with pkgs; [
    anki-bin
    kdePackages.kdenlive
    picard
    rsgain
  ];
  environment.sessionVariables = { 
    DRI_PRIME = "1002:7480"; # Prioritise dGPU over iGPU
  };
  boot.kernelModules = [ "ntsync" ]; # Enable NTSync
}
