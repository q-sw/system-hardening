{ lib, ... }:

let
  mkProfile = lib.mkOverride 1100;
in
{
  imports = [ ./baseline.nix ];

  hardening = {
    kernel.lockdown = mkProfile true;
    sysctl = {
      role = mkProfile "host";
      rpFilter = mkProfile 1;
      ptraceScope = mkProfile 2;
    };
    auditd.profile = mkProfile "full";
    ssh = {
      enable = mkProfile true;
      enableServer = mkProfile true;
      permitRootLogin = mkProfile "no";
    };
    pam = {
      umask = mkProfile "0027";
      shellTimeout = mkProfile 600;
    };
  };
}
