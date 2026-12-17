{ lib, ... }:

let
  mkSubProfile = lib.mkOverride 1050;
in
{
  imports = [ ./server.nix ];

  hardening = {
    # Compatibilité KVM/Kata/eBPF/Cilium : lockdown désactivé par défaut sur nœuds K8s
    kernel = {
      lockdown = mkSubProfile false;
      iommu = mkSubProfile "pt";
    };
    sysctl = {
      role = mkSubProfile "k8s-node";
      # Loose rp_filter requis pour routage asymétrique Cilium / BGP / WireGuard
      rpFilter = mkSubProfile 2;
    };
    apparmor.enable = mkSubProfile true;
  };
}
