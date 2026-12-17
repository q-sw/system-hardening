{ lib, ... }:

{
  options.hardening.usbguard = {
    enable = lib.mkEnableOption "Filtrage des périphériques USB par liste blanche via USBGuard (ANSSI R27)";

    implicitPolicyTarget = lib.mkOption {
      type = lib.types.enum [
        "block"
        "reject"
        "allow"
      ];
      default = "block";
      description = "Action par défaut appliquée aux périphériques USB non autorisés.";
    };

    ipcAllowedUsers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "root" ];
      description = "Utilisateurs autorisés à administrer USBGuard via IPC.";
    };

    rules = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "Règles USBGuard déclaratives (null = laisse USBGuard gérer sa politique ou générer au boot).";
    };
  };

  imports = [ ./config.nix ];
}
