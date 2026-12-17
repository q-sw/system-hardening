{ lib, ... }:

{
  options.hardening.ssh = {
    enable = lib.mkEnableOption "Durcissement OpenSSH serveur et client (ANSSI SSH / CIS 5.2)";

    enableServer = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Active et durcit le démon sshd (mettre à false sur un poste client uniquement).";
    };

    ports = lib.mkOption {
      type = lib.types.listOf lib.types.port;
      default = [ 22 ];
      description = "Ports d'écoute du serveur OpenSSH.";
    };

    permitRootLogin = lib.mkOption {
      type = lib.types.enum [
        "no"
        "prohibit-password"
      ];
      default = "no";
      description = "Politique de connexion SSH pour root (no recommandé en production).";
    };

    allowUsers = lib.mkOption {
      type = lib.types.nullOr (lib.types.listOf lib.types.str);
      default = null;
      description = "Liste blanche d'utilisateurs autorisés à se connecter en SSH (null = non restreint).";
    };

    maxAuthTries = lib.mkOption {
      type = lib.types.ints.between 1 6;
      default = 3;
      description = "Nombre maximal de tentatives d'authentification par connexion.";
    };

    clientAliveInterval = lib.mkOption {
      type = lib.types.int;
      default = 300;
      description = "Intervalle en secondes avant envoi d'un keepalive client.";
    };

    clientAliveCountMax = lib.mkOption {
      type = lib.types.int;
      default = 2;
      description = "Nombre maximal de keepalives sans réponse avant déconnexion.";
    };

    enablePkcs11Client = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Autorise OpenSC PKCS#11 (YubiKey/smartcard) dans l'agent SSH client.";
    };
  };

  imports = [ ./config.nix ];
}
