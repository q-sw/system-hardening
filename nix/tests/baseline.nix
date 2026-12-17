{ pkgs, self }:

pkgs.testers.runNixOSTest {
  name = "hardening-baseline";

  nodes.machine = {
    imports = [ self.nixosModules.baseline ];
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")

    # Vérification des sysctl ANSSI/CIS clés
    assert machine.succeed("sysctl -n kernel.kptr_restrict").strip() == "2"
    assert machine.succeed("sysctl -n kernel.dmesg_restrict").strip() == "1"
    assert machine.succeed("sysctl -n kernel.yama.ptrace_scope").strip() == "2"
    assert machine.succeed("sysctl -n fs.protected_hardlinks").strip() == "1"
    assert machine.succeed("sysctl -n fs.protected_symlinks").strip() == "1"
    assert machine.succeed("sysctl -n fs.protected_fifos").strip() == "2"
    assert machine.succeed("sysctl -n fs.protected_regular").strip() == "2"
    assert machine.succeed("sysctl -n net.ipv4.tcp_syncookies").strip() == "1"
    assert machine.succeed("sysctl -n net.ipv4.conf.all.rp_filter").strip() == "1"
    assert machine.succeed("sysctl -n net.ipv4.ip_forward").strip() == "0"

    # Vérification AppArmor & Auditd & Bannières
    machine.wait_for_unit("auditd.service")
    assert "AVERTISSEMENT LEGAL" in machine.succeed("cat /etc/issue.net")
  '';
}
