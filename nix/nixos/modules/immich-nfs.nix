{ config, ... }:
{
  boot.supportedFilesystems = [ "nfs" ];

  fileSystems."/mnt/immich" = {
    device = "${config.homelab.truenas.address}:/mnt/homelab/immich";
    fsType = "nfs";
    options = [
      "nfsvers=4.2"
      "_netdev"                          # wait for the network before mounting
      "nofail"                           # don't hang boot if the NAS is down
      "x-systemd.mount-timeout=30s"
    ];
  };

  # Start Docker after the mount is attempted, but not *require* it,
  # so Vault/Caddy still come up if the NAS is off.
  systemd.services.docker = {
    after = [ "mnt-immich.mount" ];
    wants = [ "mnt-immich.mount" ];
  };
}
