{ config, lib, ... }:

let
  cfg = config.hardening.auditd;

  minimalRules = [
    # Identité et comptes (CIS 4.1.4)
    "-w /etc/group -p wa -k identity"
    "-w /etc/passwd -p wa -k identity"
    "-w /etc/shadow -p wa -k identity"
    # Privilèges et authentification (CIS 4.1.14)
    "-w /etc/sudoers -p wa -k scope"
    "-w /etc/sudoers.d/ -p wa -k scope"
    "-w /etc/pam.d/ -p wa -k auth"
    "-w /etc/ssh/sshd_config -p wa -k sshd"
    # Chargement et déchargement de modules noyau (CIS 4.1.16)
    "-a always,exit -F arch=b64 -S init_module,finit_module,delete_module -k modules"
  ];

  fullExtraRules = [
    # Modifications d'horloge système (CIS 4.1.3)
    "-a always,exit -F arch=b64 -S adjtimex,settimeofday,clock_settime -k time-change"
    "-w /etc/localtime -p wa -k time-change"
    # Environnement réseau (CIS 4.1.5)
    "-a always,exit -F arch=b64 -S sethostname,setdomainname -k system-locale"
    "-w /etc/hosts -p wa -k system-locale"
    # Modifications de permissions et propriétaires (CIS 4.1.8)
    "-a always,exit -F arch=b64 -S chmod,fchmod,fchmodat -F auid>=1000 -F auid!=4294967295 -k perm_mod"
    "-a always,exit -F arch=b64 -S chown,fchown,fchownat,lchown -F auid>=1000 -F auid!=4294967295 -k perm_mod"
    "-a always,exit -F arch=b64 -S setxattr,lsetxattr,fsetxattr,removexattr,lremovexattr,fremovexattr -F auid>=1000 -F auid!=4294967295 -k perm_mod"
    # Tentatives d'accès refusées (CIS 4.1.9)
    "-a always,exit -F arch=b64 -S creat,open,openat,truncate,ftruncate -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k access"
    "-a always,exit -F arch=b64 -S creat,open,openat,truncate,ftruncate -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k access"
  ];
in
{
  config = lib.mkIf cfg.enable {
    security.auditd.enable = lib.mkDefault true;
    security.audit = {
      enable = lib.mkDefault true;
      rules =
        minimalRules
        ++ lib.optionals (cfg.profile == "full") fullExtraRules
        ++ lib.optionals cfg.auditExecve [
          "-a exit,always -F arch=b64 -S execve -k exec"
        ]
        ++ cfg.extraRules;
    };
  };
}
