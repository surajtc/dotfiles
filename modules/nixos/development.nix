{pkgs, ...}: {
  virtualisation.docker.enable = true;

  environment.systemPackages = with pkgs; [
    git
    graphify
    neovim
    chromium
    firefox
    pciutils
    mesa-demos
    vulkan-tools
    lm_sensors
    procps
    psmisc
  ];

}
