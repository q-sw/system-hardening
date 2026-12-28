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
    # Obligatoire avec Cilium eBPF : le rpfilter strict NixOS (table mangle) droppe
    # les paquets retour sur les interfaces veth lxc* routées via cilium_host.
    firewall.checkReversePath = mkSubProfile false;
    apparmor.enable = mkSubProfile true;
  };
}
