{ lib, ... }:

{
  options.hardening.apparmor = {
    enable = lib.mkEnableOption "Activation du contrôle d'accès obligatoire AppArmor (ANSSI R37 / CIS 1.6)";

    killUnconfinedConfinables = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Tue les processus confinables lancés sans profil AppArmor actif.";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Paquets de profils AppArmor supplémentaires.";
    };
  };

  imports = [ ./config.nix ];
}
