{ lib, ... }:

let
  mkProfile = lib.mkOverride 1100;
in
{
  imports = [ ./baseline.nix ];

  hardening = {
    kernel = {
      lockdown = mkProfile false;
      iommu = mkProfile "pt";
    };
    sysctl = {
      role = mkProfile "workstation";
      # Mode loose (2) compatible Docker, Kind, Cilium et tunnels VPN
      rpFilter = mkProfile 2;
      ptraceScope = mkProfile 1;
    };
    ssh = {
      enable = mkProfile true;
      enableServer = mkProfile false;
      enablePkcs11Client = mkProfile true;
    };
    pam = {
      umask = mkProfile "0027";
      shellTimeout = mkProfile null;
      idleLockSec = mkProfile "15min";
    };
    systemd.hidePid = mkProfile false;
    firewall.allowPing = mkProfile true;
  };

  # ANSSI poste : désactiver l'impression par défaut (surchargeable)
  services.printing.enable = mkProfile false;
}
