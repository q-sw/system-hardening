{ lib, ... }:

{
  options.hardening.storage = {
    enable = lib.mkEnableOption "Durcissement stockage et racine éphémère (impermanence tmpfs)";

    impermanence = {
      enable = lib.mkEnableOption "Racine volatile en RAM (tmpfs sur /) avec persistance explicite";

      persistentPath = lib.mkOption {
        type = lib.types.str;
        default = "/persistent";
        description = "Point de montage de la partition persistante.";
      };

      rootTmpfsSize = lib.mkOption {
        type = lib.types.str;
        default = "2G";
        description = "Taille maximale allouée au tmpfs racine /.";
      };

      directories = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "/var/log"
          "/var/lib/nixos"
          "/var/lib/systemd/coredump"
        ];
        description = "Répertoires persistés entre deux redémarrages.";
      };

      files = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "/etc/machine-id"
          "/etc/ssh/ssh_host_ed25519_key"
          "/etc/ssh/ssh_host_ed25519_key.pub"
        ];
        description = "Fichiers persistés entre deux redémarrages.";
      };
    };
  };

  imports = [ ./config.nix ];
}
