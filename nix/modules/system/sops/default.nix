{ lib, ... }:

{
  options.hardening.sops = {
    enable = lib.mkEnableOption "Intégration SOPS + age pour les secrets chiffrés (nécessite le module sops-nix)";

    sshKeyPaths = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "/etc/ssh/ssh_host_ed25519_key" ];
      description = "Clés SSH hôte utilisées par sops-nix pour déchiffrer les secrets.";
    };

    ageKeyFile = lib.mkOption {
      type = lib.types.str;
      default = "/var/lib/sops-nix/key.txt";
      description = "Chemin de repli de la clé age locale générée si absente.";
    };
  };

  imports = [ ./config.nix ];
}
