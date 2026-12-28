{ config, lib, ... }:

let
  cfg = config.hardening.firewall;

  v4DestRules = lib.concatMapStringsSep "\n" (
    dest: "iptables -A OUTPUT -d ${dest} -j ACCEPT"
  ) cfg.egress.allowedIPv4Destinations;

  v6DestRules = lib.concatMapStringsSep "\n" (
    dest: "ip6tables -A OUTPUT -d ${dest} -j ACCEPT"
  ) cfg.egress.allowedIPv6Destinations;

  v4TcpPortRules = lib.concatMapStringsSep "\n" (
    p: "iptables -A OUTPUT -p tcp --dport ${toString p} -j ACCEPT"
  ) cfg.egress.allowedTCPPorts;

  v4UdpPortRules = lib.concatMapStringsSep "\n" (
    p: "iptables -A OUTPUT -p udp --dport ${toString p} -j ACCEPT"
  ) cfg.egress.allowedUDPPorts;

  v6TcpPortRules = lib.concatMapStringsSep "\n" (
    p: "ip6tables -A OUTPUT -p tcp --dport ${toString p} -j ACCEPT"
  ) cfg.egress.allowedTCPPorts;

  v6UdpPortRules = lib.concatMapStringsSep "\n" (
    p: "ip6tables -A OUTPUT -p udp --dport ${toString p} -j ACCEPT"
  ) cfg.egress.allowedUDPPorts;
in
{
  config = lib.mkIf cfg.enable {
    networking.firewall = {
      enable = lib.mkDefault true;
      allowPing = lib.mkDefault cfg.allowPing;
      checkReversePath = lib.mkDefault cfg.checkReversePath;
      logRefusedPackets = lib.mkDefault cfg.logRefused;
      logRefusedConnections = lib.mkDefault cfg.logRefused;
      logRefusedUnicastsOnly = lib.mkDefault cfg.logRefused;

      extraCommands = lib.mkIf cfg.egress.enable ''
        iptables -F OUTPUT
        iptables -A OUTPUT -o lo -j ACCEPT
        iptables -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
        ${v4DestRules}
        ${v4TcpPortRules}
        ${v4UdpPortRules}
        iptables -P OUTPUT DROP

        ip6tables -F OUTPUT
        ip6tables -A OUTPUT -o lo -j ACCEPT
        ip6tables -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
        ${v6DestRules}
        ${v6TcpPortRules}
        ${v6UdpPortRules}
        ip6tables -P OUTPUT DROP
      '';

      extraStopCommands = lib.mkIf cfg.egress.enable ''
        iptables -P OUTPUT ACCEPT || true
        iptables -F OUTPUT || true
        ip6tables -P OUTPUT ACCEPT || true
        ip6tables -F OUTPUT || true
      '';
    };

    services.resolved.enable = lib.mkIf cfg.antiDnsLeak.enable (lib.mkDefault false);

    services.dnsmasq = lib.mkIf cfg.antiDnsLeak.enable {
      enable = lib.mkDefault true;
      resolveLocalQueries = lib.mkDefault true;
      settings = {
        listen-address = lib.mkDefault [
          "127.0.0.1"
          "::1"
        ];
        bind-interfaces = lib.mkDefault true;
        no-resolv = lib.mkDefault true;
        cache-size = lib.mkDefault 0;
        log-queries = lib.mkDefault true;
        server = lib.mkDefault cfg.antiDnsLeak.upstreamServers;
      };
    };
  };
}
