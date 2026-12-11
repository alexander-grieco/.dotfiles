{
  services.rex = {
    enable = true;
    tailscaleServe.enable = true;
    tailnetAllowIdentified = true;
  };
  users.users.alex.extraGroups = [ "rex" ];
}
