{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.hardening.ssh;
in
{
  config = lib.mkIf cfg.enable {
    services.openssh = lib.mkIf cfg.enableServer {
      enable = lib.mkDefault true;
      ports = lib.mkDefault cfg.ports;
      openFirewall = lib.mkDefault true;

      settings = {
        PermitRootLogin = lib.mkDefault cfg.permitRootLogin;
        PasswordAuthentication = lib.mkDefault false;
        KbdInteractiveAuthentication = lib.mkDefault false;
        PubkeyAuthentication = lib.mkDefault true;
        AuthenticationMethods = lib.mkDefault "publickey";
        PermitEmptyPasswords = lib.mkDefault false;
        X11Forwarding = lib.mkDefault false;
        AllowTcpForwarding = lib.mkDefault "no";
        AllowAgentForwarding = lib.mkDefault false;
        MaxAuthTries = lib.mkDefault cfg.maxAuthTries;
        LoginGraceTime = lib.mkDefault 30;
        ClientAliveInterval = lib.mkDefault cfg.clientAliveInterval;
        ClientAliveCountMax = lib.mkDefault cfg.clientAliveCountMax;
        LogLevel = lib.mkDefault "VERBOSE";
        UseDns = lib.mkDefault false;
        # Cryptographie durcie ANSSI / CIS
        KexAlgorithms = lib.mkDefault [
          "sntrup761x25519-sha512@openssh.com"
          "curve25519-sha256"
          "curve25519-sha256@libssh.org"
          "diffie-hellman-group18-sha512"
          "diffie-hellman-group16-sha512"
        ];
        Ciphers = lib.mkDefault [
          "chacha20-poly1305@openssh.com"
          "aes256-gcm@openssh.com"
          "aes128-gcm@openssh.com"
          "aes256-ctr"
        ];
        Macs = lib.mkDefault [
          "hmac-sha2-512-etm@openssh.com"
          "hmac-sha2-256-etm@openssh.com"
          "umac-128-etm@openssh.com"
        ];
      }
      // lib.optionalAttrs (cfg.allowUsers != null) {
        AllowUsers = lib.mkDefault cfg.allowUsers;
      };
    };

    programs.ssh.agentPKCS11Whitelist = lib.mkIf cfg.enablePkcs11Client (
      lib.mkDefault "${pkgs.opensc}/lib/opensc-pkcs11.so"
    );
  };
}
