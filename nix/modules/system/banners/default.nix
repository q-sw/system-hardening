{ lib, ... }:

{
  options.hardening.banners = {
    enable = lib.mkEnableOption "Bannières légales de connexion (/etc/issue, /etc/issue.net, /etc/motd, SSH)";

    text = lib.mkOption {
      type = lib.types.str;
      default = ''
        ********************************************************************************
        *                              AVERTISSEMENT LEGAL                             *
        *                                                                              *
        * Acces strictement reserve aux personnes autorisees.                          *
        * Toute activite sur ce systeme est journalisee et peut etre auditee.          *
        ********************************************************************************
      '';
      description = "Texte affiché avant et après connexion (console et SSH).";
    };
  };

  imports = [ ./config.nix ];
}
