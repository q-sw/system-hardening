{ lib, ... }:

{
  options.hardening.pam = {
    enable = lib.mkEnableOption "Durcissement PAM, sessions, limites noyau et umask (ANSSI R30-R32/R36)";

    umask = lib.mkOption {
      type = lib.types.enum [
        "0027"
        "0077"
      ];
      default = "0027";
      description = "Masque de création de fichiers par défaut pour les sessions interactives (0077 en ANSSI Renforcé).";
    };

    shellTimeout = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = 900;
      description = "Délai d'inactivité shell TMOUT en secondes (null pour désactiver).";
    };

    idleLockSec = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "15min";
      description = "Délai systemd-logind avant verrouillage automatique de session (null pour désactiver).";
    };

    immutableUsers = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Interdit les modifications de comptes locaux hors Nix (users.mutableUsers = false).";
    };
  };

  imports = [ ./config.nix ];
}
