{ config, lib, ... }:

let
  cfg = config.hardening.pam;
in
{
  config = lib.mkIf cfg.enable {
    security.pam.loginLimits = [
      {
        domain = "*";
        type = "hard";
        item = "core";
        value = "0";
      }
      {
        domain = "*";
        type = "soft";
        item = "core";
        value = "0";
      }
    ];

    users.mutableUsers = lib.mkIf cfg.immutableUsers (lib.mkDefault false);

    environment.extraInit = lib.concatStringsSep "\n" (
      [ "umask ${cfg.umask}" ]
      ++ lib.optionals (cfg.shellTimeout != null) [
        "export TMOUT=${toString cfg.shellTimeout}"
        "readonly TMOUT"
      ]
    );

    services.logind.settings.Login = lib.mkIf (cfg.idleLockSec != null) {
      IdleAction = lib.mkDefault "lock";
      IdleActionSec = lib.mkDefault cfg.idleLockSec;
    };
  };
}
