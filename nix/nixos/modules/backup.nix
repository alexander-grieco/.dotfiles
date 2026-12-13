{ config, pkgs, ... }:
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
  systemd.services.uptime-kuma-dump = {
    description = "Consistent copy of Uptime Kuma's SQLite DB for Backrest";
    startAt = "00:15"; # before Backrest's 00:30 run
    serviceConfig.Type = "oneshot";
    script = ''
      dir=/home/alex/homelab/services/uptime-kuma
      mkdir -p $dir/data
      ${pkgs.sqlite}/bin/sqlite3 $dir/db/kuma.db ".backup '$dir/data/kuma.db'"
    '';
  };
}
