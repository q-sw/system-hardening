{ config, lib, ... }:

let
  cfg = config.hardening.banners;
in
{
  config = lib.mkIf cfg.enable {
    environment.etc = {
      "issue".text = lib.mkDefault cfg.text;
      "issue.net".text = lib.mkDefault cfg.text;
      "motd".text = lib.mkDefault cfg.text;
    };

    services.openssh.settings.Banner = lib.mkDefault "/etc/issue.net";
  };
}
