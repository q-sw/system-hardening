{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.hardening.apparmor;
in
{
  config = lib.mkIf cfg.enable {
    security.apparmor = {
      enable = lib.mkDefault true;
      killUnconfinedConfinables = lib.mkDefault cfg.killUnconfinedConfinables;
      packages = [ pkgs.apparmor-profiles ] ++ cfg.extraPackages;
    };
  };
}
