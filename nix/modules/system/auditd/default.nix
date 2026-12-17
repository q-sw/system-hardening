{ lib, ... }:

{
  options.hardening.auditd = {
    enable = lib.mkEnableOption "Journalisation et audit des appels système via auditd (ANSSI R38 / CIS 4.1)";

    profile = lib.mkOption {
      type = lib.types.enum [
        "minimal"
        "full"
      ];
      default = "full";
      description = "Niveau de règles : minimal (identité, auth, modules noyau) ou full (CIS 4.1 + ANSSI complet).";
    };

    auditExecve = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Journalise tous les appels système execve 64-bit (très verbeux sur poste de dev).";
    };

    extraRules = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Règles auditd supplémentaires à ajouter.";
    };
  };

  imports = [ ./config.nix ];
}
