{ lib, ... }:

{
  options.hardening.sudo = {
    enable = lib.mkEnableOption "Durcissement de sudo (ANSSI R33 / CIS 5.3)";

    execWheelOnly = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Restreint l'exécution du binaire sudo aux membres du groupe wheel.";
    };

    timestampTimeout = lib.mkOption {
      type = lib.types.int;
      default = 5;
      description = "Durée de validité en minutes du cache d'authentification sudo (0 = mot de passe à chaque fois).";
    };

    enableIoLog = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Active la journalisation I/O des sessions sudo dans /var/log/sudo-io.";
    };
  };

  imports = [ ./config.nix ];
}
