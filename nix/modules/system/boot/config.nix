{ config, lib, ... }:

let
  cfg = config.hardening.boot;
in
{
  config = lib.mkIf cfg.enable {
    boot.loader.systemd-boot = {
      editor = lib.mkIf cfg.disableBootEditor (lib.mkDefault false);
      configurationLimit = lib.mkDefault cfg.configurationLimit;
    };
  };
}
