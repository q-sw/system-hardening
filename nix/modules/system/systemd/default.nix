{ lib, ... }:

{
  options.hardening.systemd = {
    enable = lib.mkEnableOption "Durcissement systemd, montages temporaires et /proc (ANSSI R22/R28 / CIS 1.1/1.5)";

    disableEmergencyMode = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Désactive le shell root d'urgence systemd en cas d'échec de démarrage.";
    };

    disableCoredump = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Désactive systemd-coredump pour éviter la fuite de secrets mémoire sur disque.";
    };

    hardenTmpAndShm = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Monte /tmp en tmpfs nettoyé au démarrage et durcit /dev/shm (nosuid,nodev,noexec).";
    };

    hidePid = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Monte /proc avec hidepid=2 (les utilisateurs ne voient que leurs propres processus).";
    };
  };

  imports = [ ./config.nix ];
}
