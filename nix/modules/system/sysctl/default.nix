{ lib, ... }:

{
  options.hardening.sysctl = {
    enable = lib.mkEnableOption "Durcissement sysctl noyau, système de fichiers et réseau (ANSSI R9/R12/R13/R14 & CIS)";

    role = lib.mkOption {
      type = lib.types.enum [
        "host"
        "workstation"
        "k8s-node"
        "router"
      ];
      default = "host";
      description = "Profil réseau/noyau adaptant le forwarding IP, BPF et rp_filter au rôle de la machine.";
    };

    ptraceScope = lib.mkOption {
      type = lib.types.ints.between 0 3;
      default = 2;
      description = "Niveau Yama ptrace_scope (1 = processus parents, 2 = admin uniquement, 3 = aucun).";
    };

    rpFilter = lib.mkOption {
      type = lib.types.ints.between 0 2;
      default = 1;
      description = "Filtrage par chemin inverse IPv4 (1 = strict ANSSI, 2 = loose compatible VPN/Kind/Cilium, 0 = désactivé).";
    };

    unprivilegedBpfDisabled = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Interdit l'accès eBPF aux utilisateurs non privilégiés.";
    };

    disableIpv6 = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Désactive complètement IPv6 au niveau noyau (ANSSI R13).";
    };

    extraSettings = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.oneOf [
          lib.types.int
          lib.types.str
          lib.types.bool
        ]
      );
      default = { };
      description = "Paramètres sysctl supplémentaires ou surcharges locales.";
    };
  };

  imports = [ ./config.nix ];
}
