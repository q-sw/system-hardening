{ config, lib, ... }:

let
  cfg = config.hardening.kernel;
in
{
  config = lib.mkIf cfg.enable {
    boot.kernelParams = [
      "init_on_alloc=1"
      "init_on_free=1"
      "page_alloc.shuffle=1"
      "pti=on"
      "randomize_kstack_offset=on"
      "slab_nomerge"
      "debugfs=off"
      (if cfg.nosmt then "mitigations=auto,nosmt" else "mitigations=auto")
    ]
    ++ lib.optionals (cfg.iommu == "force") [ "iommu=force" ]
    ++ lib.optionals (cfg.iommu == "pt") [ "iommu=pt" ]
    ++ lib.optionals cfg.oopsPanic [ "oops=panic" ]
    ++ lib.optionals cfg.lockdown [ "lockdown=confidentiality" ]
    ++ cfg.extraParams;

    boot.blacklistedKernelModules = lib.mkIf cfg.blacklistModules (
      [
        # Systèmes de fichiers rares / obsolètes (CIS 1.1)
        "cramfs"
        "freevxfs"
        "jffs2"
        "hfs"
        "hfsplus"
        "udf"
        # Protocoles réseau rares / non nécessaires (CIS 3.4)
        "dccp"
        "sctp"
        "rds"
        "tipc"
        "atm"
        "can"
        # Bus DMA externes exposés
        "firewire-core"
        "thunderbolt"
      ]
      ++ cfg.extraBlacklistedModules
    );
  };
}
