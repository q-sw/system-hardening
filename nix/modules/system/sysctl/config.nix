{ config, lib, ... }:

let
  cfg = config.hardening.sysctl;
  allowForwarding = cfg.role == "k8s-node" || cfg.role == "router";
in
{
  config = lib.mkIf cfg.enable {
    boot.kernel.sysctl =
      # Priorité 900 : prime sur les mkDefault (1000) de nixpkgs tout en restant
      # surchargeable directement (priorité 100) par toute machine consommatrice.
      lib.mapAttrs (_: lib.mkOverride 900) (
        {
          # --- Système de fichiers (ANSSI R14) ---
          "fs.protected_hardlinks" = 1;
          "fs.protected_symlinks" = 1;
          "fs.protected_fifos" = 2;
          "fs.protected_regular" = 2;
          "fs.suid_dumpable" = 0;

          # --- Noyau & Mémoire (ANSSI R9 / CIS 1.5) ---
          "kernel.randomize_va_space" = 2;
          "vm.mmap_min_addr" = 65536;
          "vm.mmap_rnd_bits" = 32;
          "vm.mmap_rnd_compat_bits" = 16;
          "kernel.kptr_restrict" = 2;
          "kernel.dmesg_restrict" = 1;
          "kernel.printk" = "3 3 3 3";
          "kernel.yama.ptrace_scope" = cfg.ptraceScope;
          "kernel.unprivileged_bpf_disabled" = if cfg.unprivilegedBpfDisabled then 1 else 0;
          "net.core.bpf_jit_harden" = 2;
          "kernel.kexec_load_disabled" = 1;
          "kernel.sysrq" = 0;
          "kernel.core_uses_pid" = 1;
          "kernel.perf_event_paranoid" = 2;
          "kernel.perf_cpu_time_max_percent" = 1;
          "kernel.perf_event_max_sample_rate" = 1;
          "kernel.panic_on_oops" = 1;

          # --- Réseau IPv4 (ANSSI R12 / CIS 3.1-3.3) ---
          "net.ipv4.ip_forward" = if allowForwarding then 1 else 0;
          "net.ipv4.conf.all.rp_filter" = cfg.rpFilter;
          "net.ipv4.conf.default.rp_filter" = cfg.rpFilter;
          "net.ipv4.conf.all.accept_source_route" = 0;
          "net.ipv4.conf.default.accept_source_route" = 0;
          "net.ipv4.conf.all.accept_redirects" = 0;
          "net.ipv4.conf.default.accept_redirects" = 0;
          "net.ipv4.conf.all.secure_redirects" = 0;
          "net.ipv4.conf.default.secure_redirects" = 0;
          "net.ipv4.conf.all.send_redirects" = 0;
          "net.ipv4.conf.default.send_redirects" = 0;
          "net.ipv4.conf.all.shared_media" = 0;
          "net.ipv4.conf.default.shared_media" = 0;
          "net.ipv4.conf.all.log_martians" = 1;
          "net.ipv4.conf.default.log_martians" = 1;
          "net.ipv4.conf.all.arp_filter" = 1;
          "net.ipv4.conf.all.arp_ignore" = 2;
          "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
          "net.ipv4.icmp_ignore_bogus_error_responses" = 1;
          "net.ipv4.tcp_syncookies" = 1;
          "net.ipv4.tcp_rfc1337" = 1;

          # --- Réseau IPv6 (CIS 3.3 / ANSSI R13) ---
          "net.ipv6.conf.all.forwarding" = if allowForwarding then 1 else 0;
          "net.ipv6.conf.default.forwarding" = if allowForwarding then 1 else 0;
          "net.ipv6.conf.all.accept_redirects" = 0;
          "net.ipv6.conf.default.accept_redirects" = 0;
          "net.ipv6.conf.all.accept_source_route" = 0;
          "net.ipv6.conf.default.accept_source_route" = 0;
          "net.ipv6.conf.all.accept_ra" = 0;
          "net.ipv6.conf.default.accept_ra" = 0;
        }
        // lib.optionalAttrs cfg.disableIpv6 {
          "net.ipv6.conf.all.disable_ipv6" = 1;
          "net.ipv6.conf.default.disable_ipv6" = 1;
        }
        // lib.optionalAttrs (cfg.role == "k8s-node") {
          "net.bridge.bridge-nf-call-iptables" = 1;
          "net.bridge.bridge-nf-call-ip6tables" = 1;
        }
      )
      // cfg.extraSettings;
  };
}
