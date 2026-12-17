# Matrice de Conformité Unifiée (ANSSI BP-028 v2.0 & CIS Benchmark)

Ce document est la **source de vérité unique** reliant chaque contrôle de durcissement à son implémentation dans :
- les **modules NixOS** (`nix/modules/system/*` et `nix/modules/home/*`),
- la **collection Ansible `qsw.hardening`** (`ansible/roles/*`) pour **Linux (Debian/Ubuntu)** et **FreeBSD**.

| Domaine | Référence ANSSI / CIS | Contrôle | Module NixOS | Rôle Ansible (Linux) | Rôle Ansible (FreeBSD) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Bootloader** | ANSSI R5 / CIS 1.4 | Verrouillage éditeur `systemd-boot` | `hardening.boot` | `kernel` | N/A |
| **Noyau (Boot)** | ANSSI R8, R11, R15 / CIS 1.5 | `init_on_alloc/free`, `pti=on`, `slab_nomerge`, `page_alloc.shuffle`, `iommu`, `lockdown` | `hardening.kernel` | `kernel` | N/A |
| **Noyau (Modules)** | ANSSI R10 / CIS 1.1, 3.4 | Blacklist FS/protocoles rares (`cramfs`, `udf`, `dccp`, `sctp`, `rds`, `tipc`, `firewire`, `thunderbolt`) | `hardening.kernel` | `kernel` | N/A |
| **Sysctl Noyau** | ANSSI R9 / CIS 1.5 | `kptr_restrict=2`, `dmesg_restrict=1`, `yama.ptrace_scope`, `unprivileged_bpf_disabled`, `perf_event_paranoid`, `kexec_load_disabled`, `sysrq=0` | `hardening.sysctl` | `sysctl` | `sysctl` (`security.bsd.*`) |
| **Sysctl FS** | ANSSI R14 | `protected_hardlinks=1`, `protected_symlinks=1`, `protected_fifos=2`, `protected_regular=2`, `suid_dumpable=0` | `hardening.sysctl` | `sysctl` | `os_base` / ZFS |
| **Sysctl Réseau IPv4/IPv6** | ANSSI R12, R13 / CIS 3.1-3.3 | `rp_filter`, `tcp_syncookies`, `tcp_rfc1337`, `accept_redirects=0`, `accept_source_route=0`, `log_martians=1`, `arp_filter/ignore`, `accept_ra=0`, `bpf_jit_harden=2` | `hardening.sysctl` | `sysctl` | `sysctl` (anti-forwarding, blackhole, ICMP) |
| **MAC (LSM)** | ANSSI R37 / CIS 1.6 | AppArmor activé + profils en mode `enforce` | `hardening.apparmor` | `apparmor` | N/A |
| **Audit Système** | ANSSI R38 / CIS 4.1 | `auditd` : temps, identité, réseau, auth/sudoers/PAM/SSH, `perm_mod`, `EACCES/EPERM`, modules noyau, `execve` | `hardening.auditd` | `auditd` | Optionnel (`auditd` FreeBSD) |
| **SSH** | ANSSI SSH / CIS 5.2 | `PasswordAuthentication=no`, `PermitRootLogin=no/prohibit-password`, `X11Forwarding=no`, `MaxAuthTries=3`, crypto moderne (Curve25519, ChaCha20/AES-GCM, ETM), `Banner` | `hardening.ssh` | `ssh` | `ssh` |
| **Pare-feu & DNS** | ANSSI R12 / CIS 3.5 | Filtrage entrant par défaut + journalisation + option `OUTPUT DROP` IPv4/IPv6 + option `dnsmasq` local anti-fuite DNS | `hardening.firewall` | `firewall` (`nftables`) | `firewall` (`pf` + `antispoof`) |
| **Élévation Privilèges** | ANSSI R33 / CIS 5.3 | `sudo` (`execWheelOnly`, `use_pty`, `logfile`, `iolog`, `timeout`) / FreeBSD `doas` (`0400`) | `hardening.sudo` | `privilege_escalation` (`sudo`) | `privilege_escalation` (`doas`) |
| **PAM / Comptes / Sessions** | ANSSI R30-R32, R36 / CIS 5.4 | `umask 0077`, `TMOUT`, `logind` idle lock, `core=0`, `faillock`, `pwquality`, `users.mutableUsers` | `hardening.pam` | `pam` + `os_base` | `os_base` |
| **Systemd & Montage** | ANSSI R22, R28 / CIS 1.1, 1.5 | `enableEmergencyMode=false`, `coredump=false`, `/tmp` & `/dev/shm` `noexec,nosuid,nodev`, `/proc` `hidepid=2` | `hardening.systemd` | `os_base` | `os_base` (`rc.conf`, `clear_tmp`, `dumpdev=NO`) |
| **Bannières Légales** | CIS 1.7 | `/etc/issue`, `/etc/issue.net`, `/etc/motd` | `hardening.banners` | `os_base` | `os_base` |
| **Périphériques USB** | ANSSI R27 | `usbguard` politique `block` par défaut + liste blanche déclarative | `hardening.usbguard` | — | — |
| **Stockage & Chiffrement** | ANSSI R28-R29 | Disko LUKS2 (`argon2id`) + partitions séparées (`nodev,nosuid,noexec`) + option `impermanence` (`tmpfs` `/`) | `hardening.storage` + `lib.mkHardenedDisko` | — | ZFS (`setuid=off,exec=off`) + GELI swap |
| **Secrets** | Doctrine SRE | Zéro secret en clair dans Git (`sops-nix` via host SSH ED25519 / age) | `hardening.sops` | — (Vault/SOPS externe) | — (Vault/SOPS externe) |
| **Navigateur (User)** | CIS / ANSSI Poste | Firefox policies (télémétrie/Pocket/Studies off, `signon.rememberSignons=false`, DoH configurable, uBlock) | `homeManagerModules.firefox` | — | — |
