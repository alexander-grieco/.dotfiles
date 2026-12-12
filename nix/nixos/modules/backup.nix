{ config, ... }:
{
  boot.supportedFilesystems = [ "nfs" ];
  fileSystems."/mnt/backups" = {
    device = "${config.homelab.truenas.address}:/mnt/homelab/backups";
    fsType = "nfs";
    options = [
      "nfsvers=4.2"
      "_netdev"
      "nofail"
      "x-systemd.mount-timeout=30s"
    ];
  };
}
