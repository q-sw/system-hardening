{ lib, ... }:

{
  options.hardening.kernel = {
    enable = lib.mkEnableOption "Durcissement des paramètres noyau et liste noire de modules (ANSSI R8/R10/R11/R15)";

    lockdown = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Active lockdown=confidentiality pour verrouiller l'accès mémoire noyau depuis root.";
    };

    nosmt = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Désactive le Simultaneous Multithreading (Hyper-Threading) contre les attaques spéculatives.";
    };

    iommu = lib.mkOption {
      type = lib.types.enum [
        "force"
        "pt"
        "none"
      ];
      default = "force";
      description = "Mode IOMMU : force (strict), pt (passthrough performant) ou none.";
    };

    oopsPanic = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Force un kernel panic sur oops pour éviter tout état mémoire corrompu.";
    };

    blacklistModules = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Place sur liste noire les systèmes de fichiers et protocoles réseau obsolètes/rares.";
    };

    extraBlacklistedModules = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Modules noyau supplémentaires à placer sur liste noire (ex: usb-storage, bluetooth).";
    };

    extraParams = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Paramètres noyau additionnels à ajouter à boot.kernelParams.";
    };
  };

  imports = [ ./config.nix ];
}
