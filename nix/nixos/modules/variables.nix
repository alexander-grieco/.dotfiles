{ lib, ... }:
{
  options.homelab.truenas.address = lib.mkOption {
    type = lib.types.str;
    description = "LAN IP of the TrueNAS server.";
  };
}
