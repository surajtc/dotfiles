{pkgs, ...}: let
  confDir = "/var/lib/protonvpn";

  importProfiles = pkgs.writeShellScript "import-wireguard-profiles" ''
    shopt -s nullglob
    for conf in ${confDir}/*.conf; do
      name=$(basename "$conf" .conf)
      if ${pkgs.networkmanager}/bin/nmcli -t -f NAME connection show | grep -qxF "$name"; then
        continue
      fi
      ${pkgs.networkmanager}/bin/nmcli connection import type wireguard file "$conf"
      ${pkgs.networkmanager}/bin/nmcli connection modify "$name" connection.autoconnect no
    done
  '';
in {
  systemd.tmpfiles.rules = ["d ${confDir} 0700 root root -"];

  systemd.services.wireguard-profiles = {
    description = "Import WireGuard profiles into NetworkManager";
    after = ["NetworkManager.service"];
    wants = ["NetworkManager.service"];
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = importProfiles;
    };
  };

  systemd.paths.wireguard-profiles = {
    wantedBy = ["multi-user.target"];
    pathConfig = {
      PathChanged = confDir;
      Unit = "wireguard-profiles.service";
    };
  };
}
