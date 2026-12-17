{ lib }:

{
  # Génère une configuration Disko GPT + LUKS2 (Argon2id) + LVM conforme ANSSI/CIS
  # avec partitions séparées (nodev,nosuid,noexec).
  mkHardenedDisko =
    {
      device ? "/dev/nvme0n1",
      espSize ? "1G",
      rootSize ? "60G",
      nixSize ? "100G",
      varLogSize ? "10G",
      auditSize ? "10G",
      homeSize ? "100%FREE",
      allowDiscards ? true,
      luksName ? "crypted",
      vgName ? "vg_root",
    }:
    {
      disk.main = {
        inherit device;
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = espSize;
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            luks = {
              size = "100%";
              content = {
                type = "luks";
                name = luksName;
                extraFormatArgs = [
                  "--type"
                  "luks2"
                  "--pbkdf"
                  "argon2id"
                  "--hash"
                  "sha512"
                ];
                settings = {
                  inherit allowDiscards;
                };
                content = {
                  type = "lvm_pv";
                  vg = vgName;
                };
              };
            };
          };
        };
      };

      lvm_vg.${vgName} = {
        type = "lvm_vg";
        lvs = {
          root = {
            size = rootSize;
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
              mountOptions = [
                "defaults"
                "noatime"
              ];
            };
          };
          nix = {
            size = nixSize;
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/nix";
              mountOptions = [
                "defaults"
                "noatime"
                "nodev"
              ];
            };
          };
          var_log = {
            size = varLogSize;
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/var/log";
              mountOptions = [
                "defaults"
                "nodev"
                "nosuid"
                "noexec"
              ];
            };
          };
          audit = {
            size = auditSize;
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/var/log/audit";
              mountOptions = [
                "defaults"
                "nodev"
                "nosuid"
                "noexec"
              ];
            };
          };
          home = {
            size = homeSize;
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/home";
              mountOptions = [
                "defaults"
                "nodev"
                "nosuid"
              ];
            };
          };
        };
      };
    };

  # Helper pur pour combiner des règles sysctl avec priorité mkDefault
  mkDefaultSysctl = lib.mapAttrs (_: lib.mkDefault);
}
