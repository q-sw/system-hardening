{ config, lib, ... }:

let
  cfg = config.hardening.usbguard;
in
{
  config = lib.mkIf cfg.enable {
    services.usbguard = {
      enable = lib.mkDefault true;
      implicitPolicyTarget = lib.mkDefault cfg.implicitPolicyTarget;
      presentDevicePolicy = lib.mkDefault "apply-policy";
      IPCAllowedUsers = lib.mkDefault cfg.ipcAllowedUsers;
    }
    // lib.optionalAttrs (cfg.rules != null) {
      rules = lib.mkDefault cfg.rules;
    };
  };
}
