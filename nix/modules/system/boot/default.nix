{ lib, ... }:

{
  options.hardening.boot = {
    enable = lib.mkEnableOption "Durcissement du chargeur d'amorçage (ANSSI R5 / CIS 1.4)";

    disableBootEditor = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Interdit l'édition interactive des paramètres noyau dans systemd-boot.";
    };

    configurationLimit = lib.mkOption {
      type = lib.types.int;
      default = 10;
      description = "Nombre maximal de générations conservées dans le menu de démarrage.";
    };
  };

  imports = [ ./config.nix ];
}
