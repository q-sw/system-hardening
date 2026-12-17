{ lib, ... }:

let
  mkSubProfile = lib.mkOverride 1050;
in
{
  imports = [ ./server.nix ];

  hardening = {
    kernel = {
      lockdown = mkSubProfile true;
      nosmt = mkSubProfile true;
      iommu = mkSubProfile "force";
    };
    sysctl = {
      ptraceScope = mkSubProfile 2;
      rpFilter = mkSubProfile 1;
      unprivilegedBpfDisabled = mkSubProfile true;
    };
    auditd = {
      profile = mkSubProfile "full";
      auditExecve = mkSubProfile true;
    };
    pam = {
      umask = mkSubProfile "0077";
      shellTimeout = mkSubProfile 300;
      immutableUsers = mkSubProfile true;
    };
    systemd.hidePid = mkSubProfile true;
  };
}
