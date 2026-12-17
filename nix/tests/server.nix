{ pkgs, self }:

pkgs.testers.runNixOSTest {
  name = "hardening-server";

  nodes.machine = {
    imports = [ self.nixosModules.server ];
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("sshd.service")
    machine.wait_for_unit("auditd.service")

    # Vérification configuration SSH effective
    sshd_cfg = machine.succeed("sshd -T")
    assert "permitrootlogin no" in sshd_cfg
    assert "passwordauthentication no" in sshd_cfg
    assert "x11forwarding no" in sshd_cfg
    assert "maxauthtries 3" in sshd_cfg

    # Vérification des règles auditd (CIS 4.1)
    audit_rules = machine.succeed("auditctl -l")
    assert "/etc/passwd" in audit_rules
    assert "/etc/sudoers" in audit_rules
  '';
}
