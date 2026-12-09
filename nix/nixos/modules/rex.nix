{
  services.rex.enable = true;
  services.rex.tailscaleServe.enable = true;
  users.users.alex.extraGroups = [ "rex" ];
}
