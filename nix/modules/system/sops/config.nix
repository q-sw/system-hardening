{
  config,
  lib,
  options,
  pkgs,
  ...
}:

let
  cfg = config.hardening.sops;
  hasSops = options ? sops;
in
{
  config = lib.mkIf cfg.enable (
    {
      environment.systemPackages = [
        pkgs.sops
        pkgs.age
      ];
    }
    // lib.optionalAttrs hasSops {
      sops.age = {
        sshKeyPaths = lib.mkDefault cfg.sshKeyPaths;
        keyFile = lib.mkDefault cfg.ageKeyFile;
        generateKey = lib.mkDefault true;
      };
    }
  );
}
