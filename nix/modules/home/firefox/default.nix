{ lib, ... }:

{
  options.hardening.home.firefox = {
    enable = lib.mkEnableOption "Durcissement navigateur Firefox via policies Home Manager";

    disableDoH = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Désactive DNS-over-HTTPS pour forcer l'utilisation du résolveur DNS local/entreprise.";
    };

    installUblockOrigin = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Force l'installation de l'extension uBlock Origin.";
    };
  };

  imports = [ ./config.nix ];
}
