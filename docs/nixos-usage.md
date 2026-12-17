# Guide d'utilisation — Modules NixOS (`system-hardening`)

## 1. Déclarer le Flake en entrée

Dans le `flake.nix` du projet consommateur (`nixos-setup`, `cloud-nix`, `os-factories`, `laptop-nixos`, `vm-tech`) :

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hardening = {
      url = "github:q-sw/system-hardening"; # Ou tag semver : /v0.1.0
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

## 2. Profils disponibles (`nixosModules.*`)

| Export Flake | Cas d'usage | Caractéristiques principales |
| :--- | :--- | :--- |
| `nixosModules.default` | Composition à la carte | Déclare toutes les options `hardening.*` sans rien activer par défaut |
| `nixosModules.baseline` | Socle commun (ANSSI Intermédiaire / CIS L1) | Kernel params, blacklist modules, sysctl ANSSI/CIS, AppArmor, auditd minimal, sudo, systemd, boot, banners, firewall |
| `nixosModules.workstation` | Poste de travail (`nixos-setup`, `laptop-nixos`) | `baseline` + mode sysctl `workstation` (`rp_filter=2` compatible Docker/Kind/VPN, `ptrace_scope=1`), `lockdown=false` par défaut, `hidePid=false`, `idleLock` |
| `nixosModules.server` | Serveur Linux durci | `baseline` + `ssh` durci, `auditd` complet (`cis-anssi`), `lockdown=true`, `ptrace_scope=2`, `systemd` strict |
| `nixosModules.k8s-node` | Nœud Kubernetes (`cloud-nix`) | `server` + mode sysctl `k8s-node` (`ip_forward=1`, `ipv6.forwarding=1`, `br_netfilter`, BPF compatible Cilium/Tetragon, `lockdown=false` pour KVM/Kata/eBPF) |
| `nixosModules.high-security` | ANSSI Renforcé / Élevé | `server` + `hidePid=true`, `kernel.lockdown=true`, `kernel.nosmt=true`, `pam.umask="0077"`, `pam.mutableUsers=true` (opt-in sécurisé) |
| `homeManagerModules.firefox` | Navigateur poste de travail | Policies Firefox durcies (télémétrie off, uBlock, DoH configurable) |

## 3. Exemples de surcharges propres (sans `mkForce`)

Toutes les valeurs internes des modules utilisent `lib.mkDefault`. Les surcharges se font directement dans la configuration de l'hôte :

```nix
# Exemple : Poste perso avec Kind / Homelab (nixos-setup)
{
  imports = [ inputs.hardening.nixosModules.workstation ];

  hardening = {
    sysctl.rpFilter = 2; # Loose mode pour Kind / Cilium / WireGuard
    usbguard = {
      enable = false;
    };
    sops.enable = true;
  };
}
```

```nix
# Exemple : VM technique avec egress strict (vm-tech)
{
  imports = [ inputs.hardening.nixosModules.workstation ];

  hardening = {
    kernel.lockdown = true;
    auditd.profile = "full";
    firewall = {
      antiDnsLeak.enable = true;
      egress = {
        enable = true;
        allowedIPv4Destinations = [ "10.0.0.0/8" "172.16.0.0/12" "192.168.0.0/16" ];
        allowedUDPPorts = [ 53 123 51820 ];
        allowedTCPPorts = [ 53 443 ];
      };
    };
  };
}
```

## 4. Helper Disko durci (`lib.mkHardenedDisko`)

```nix
disko.devices = inputs.hardening.lib.mkHardenedDisko {
  device = "/dev/nvme0n1";
  rootSize = "60G";
  homeSize = "100%FREE";
  auditSize = "10G";
  allowDiscards = true;
};
```
