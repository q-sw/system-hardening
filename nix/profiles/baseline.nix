{ lib, ... }:

let
  # Priorité 1200 : socle le plus bas, surchargeable par les profils dérivés (1100/1050),
  # lib.mkDefault (1000) ou toute affectation hôte (100).
  mkBase = lib.mkOverride 1200;
in
{
  imports = [ ../modules/system ];

  hardening = {
    kernel.enable = mkBase true;
    sysctl.enable = mkBase true;
    apparmor.enable = mkBase true;
    auditd = {
      enable = mkBase true;
      profile = mkBase "minimal";
    };
    sudo.enable = mkBase true;
    pam.enable = mkBase true;
    systemd.enable = mkBase true;
    boot.enable = mkBase true;
    banners.enable = mkBase true;
    firewall.enable = mkBase true;
  };
}
