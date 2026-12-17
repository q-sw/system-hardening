{ config, lib, ... }:

let
  cfg = config.hardening.sudo;
in
{
  config = lib.mkIf cfg.enable {
    security.sudo = {
      enable = lib.mkDefault true;
      execWheelOnly = lib.mkDefault cfg.execWheelOnly;
      extraConfig = lib.concatStringsSep "\n" (
        [
          "Defaults use_pty"
          "Defaults env_reset"
          "Defaults umask=0077"
          "Defaults log_host, log_year"
          ''Defaults logfile="/var/log/sudo.log"''
          "Defaults timestamp_timeout=${toString cfg.timestampTimeout}"
          ''Defaults secure_path="/run/current-system/sw/bin:/run/current-system/sw/sbin"''
        ]
        ++ lib.optionals cfg.enableIoLog [
          "Defaults log_output"
          "Defaults iolog_dir=/var/log/sudo-io"
        ]
      );
    };
  };
}
