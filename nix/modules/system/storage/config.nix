{
  config,
  lib,
  options,
  ...
}:

let
  cfg = config.hardening.storage;
  imp = cfg.impermanence;
  hasImpermanence = options ? environment && options.environment ? persistence;
in
{
  config = lib.mkIf (cfg.enable && imp.enable) (
    {
      fileSystems."/" = lib.mkDefault {
        device = "tmpfs";
        fsType = "tmpfs";
        options = [
          "defaults"
          "size=${imp.rootTmpfsSize}"
          "mode=755"
        ];
      };

      fileSystems.${imp.persistentPath}.neededForBoot = lib.mkDefault true;
    }
    // lib.optionalAttrs hasImpermanence {
      environment.persistence.${imp.persistentPath} = {
        hideMounts = lib.mkDefault true;
        inherit (imp) directories files;
      };
    }
  );
}
