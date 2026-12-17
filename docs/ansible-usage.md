# Guide d'utilisation — Collection Ansible `qsw.hardening`

La collection `qsw.hardening` vit dans le sous-dossier `ansible/` de ce dépôt et cible **Debian 12/13**, **Ubuntu 22.04/24.04** et **FreeBSD 14/15**.

## 1. Installation via `requirements.yml`

```yaml
---
collections:
  - name: https://github.com/q-sw/system-hardening.git#/ansible
    type: git
    version: main # Utiliser un tag semver en production (ex: v0.1.0)
```

```bash
ansible-galaxy collection install -r requirements.yml
```

## 2. Rôles disponibles

| Rôle | OS supportés | Rôle / Contrôles |
| :--- | :--- | :--- |
| `qsw.hardening.os_base` | Debian, Ubuntu, FreeBSD | Bannières légales, `umask`, `TMOUT`, `rc.conf` FreeBSD (`clear_tmp`, `syslogd -ss`, `dumpdev=NO`, `sendmail=NONE`), `systemd` Linux (`coredump`, `emergency`) |
| `qsw.hardening.sysctl` | Debian, Ubuntu, FreeBSD | Linux : ANSSI R9/R12/R14 + CIS IPv4/IPv6 (`/etc/sysctl.d/99-hardening.conf`). FreeBSD : `security.bsd.*`, anti-forwarding, blackhole TCP/UDP (`/etc/sysctl.conf`) |
| `qsw.hardening.ssh` | Debian, Ubuntu, FreeBSD | `/etc/ssh/sshd_config.d/01-hardening.conf` avec crypto ANSSI/CIS, `PasswordAuthentication no`, `PermitRootLogin`, validation `sshd -t` |
| `qsw.hardening.privilege_escalation` | Debian, Ubuntu, FreeBSD | Linux : `sudo` durci (`use_pty`, `noexec`, `logfile`, groupe dédié). FreeBSD : `doas` (`/usr/local/etc/doas.conf`, mode `0400`) |
| `qsw.hardening.pam` | Debian, Ubuntu | `faillock.conf`, `pwquality.conf`, `login.defs` (YESCRYPT, expiration) |
| `qsw.hardening.auditd` | Debian, Ubuntu | Règles `auditd` ANSSI/CIS (`/etc/audit/rules.d/99-hardening.rules`) |
| `qsw.hardening.apparmor` | Debian, Ubuntu | Installation `apparmor`/`apparmor-profiles` et passage en mode `enforce` |
| `qsw.hardening.firewall` | Debian, Ubuntu, FreeBSD | FreeBSD : `pf.conf` default `block drop log all` + `antispoof` + validation `pfctl -nf`. Linux : `nftables.conf` default drop entrant + stateful |
| `qsw.hardening.kernel` | Debian, Ubuntu | Blacklist des modules noyau non nécessaires (`/etc/modprobe.d/99-hardening.conf`) |
| `qsw.hardening.compliance_audit` | Debian, Ubuntu, FreeBSD | Exécution non intrusive d'un audit `lynis` ou `openscap` |

## 3. Exemple d'utilisation avec Packer (Day-1 Golden Image)

Au lieu de dupliquer des scripts shell `02-security.sh` entre `bootstrap/` et `packer/`, appeler les rôles via le provisioner `ansible` de Packer :

```hcl
provisioner "ansible" {
  playbook_file = "../ansible/playbooks/freebsd_server.yml"
  user          = "ansible"
  extra_arguments = [
    "--extra-vars", "ansible_become_method=doas"
  ]
}
```
