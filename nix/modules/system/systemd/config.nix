{ config, lib, ... }:

let
  cfg = config.hardening.systemd;
in
{
  config = lib.mkIf cfg.enable {
    systemd = {
      enableEmergencyMode = lib.mkIf cfg.disableEmergencyMode (lib.mkDefault false);
      coredump.enable = lib.mkIf cfg.disableCoredump (lib.mkDefault false);
      services.systemd-logind.serviceConfig.SupplementaryGroups = lib.mkIf cfg.hidePid [
        "proc"
      ];
    };

    boot.tmp = lib.mkIf cfg.hardenTmpAndShm {
      useTmpfs = lib.mkDefault true;
      cleanOnBoot = lib.mkDefault true;
    };

    fileSystems = {
      "/dev/shm" = lib.mkIf cfg.hardenTmpAndShm {
        device = lib.mkDefault "tmpfs";
        fsType = lib.mkDefault "tmpfs";
        options = lib.mkDefault [
          "defaults"
          "nosuid"
          "nodev"
          "noexec"
        ];
      };

      "/proc" = lib.mkIf cfg.hidePid {
        device = lib.mkDefault "proc";
        fsType = lib.mkDefault "proc";
        options = lib.mkDefault [
          "nosuid"
          "nodev"
          "noexec"
          "hidepid=2"
          "gid=proc"
        ];
        neededForBoot = true;
      };
    };

    users.groups.proc = lib.mkIf cfg.hidePid { };
  };
}
