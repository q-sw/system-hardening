{ lib, ... }:

{
  options.hardening.firewall = {
    enable = lib.mkEnableOption "Pare-feu durci, journalisation des paquets refusés, filtrage sortant et anti-fuite DNS";

    allowPing = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Autorise les requêtes ICMP Echo entrantes.";
    };

    logRefused = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Journalise les connexions et paquets refusés par le pare-feu.";
    };

    checkReversePath = lib.mkOption {
      type = lib.types.oneOf [
        lib.types.bool
        (lib.types.enum [
          "strict"
          "loose"
        ])
      ];
      default = "strict";
      description = "Mode rpfilter du pare-feu NixOS (strict par défaut ; loose ou false requis avec Cilium eBPF / WireGuard).";
    };

    egress = {
      enable = lib.mkEnableOption "Filtrage sortant strict (OUTPUT DROP IPv4 et IPv6 avec liste blanche)";

      allowedIPv4Destinations = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "10.0.0.0/8"
          "172.16.0.0/12"
          "192.168.0.0/16"
        ];
        description = "Sous-réseaux ou IPs IPv4 autorisés en sortie.";
      };

      allowedIPv6Destinations = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Préfixes ou IPs IPv6 autorisés en sortie.";
      };

      allowedTCPPorts = lib.mkOption {
        type = lib.types.listOf lib.types.port;
        default = [
          53
          443
        ];
        description = "Ports TCP autorisés en sortie vers toutes destinations.";
      };

      allowedUDPPorts = lib.mkOption {
        type = lib.types.listOf lib.types.port;
        default = [
          53
          123
        ];
        description = "Ports UDP autorisés en sortie vers toutes destinations.";
      };
    };

    antiDnsLeak = {
      enable = lib.mkEnableOption "Isolation DNS locale via dnsmasq (127.0.0.1/::1 uniquement)";

      upstreamServers = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "1.1.1.1"
          "9.9.9.9"
        ];
        description = "Serveurs DNS amont interrogés par dnsmasq.";
      };
    };
  };

  imports = [ ./config.nix ];
}
