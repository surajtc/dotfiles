{
  pkgs,
  hostVars,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/common.nix
    ../../modules/nixos/boot.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/greeter.nix
    ../../modules/nixos/icons.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/development.nix
    ../../modules/nixos/vpn.nix
  ];

  networking.hostName = hostVars.hostName;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  powerManagement.cpuFreqGovernor = "performance";
  zramSwap.enable = true;
  services.fwupd.enable = true;
  virtualisation.docker.enableOnBoot = false;
  systemd.services.NetworkManager-wait-online.enable = false;

  # HP EliteDesk 800 (i7-9700): Intel UHD 630 only, no discrete GPU.
  services.xserver.videoDrivers = ["modesetting"];
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver # VA-API video decode for Gen9+ iGPUs
  ];
}
