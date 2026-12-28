{ pkgs, self }:

pkgs.testers.runNixOSTest {
  name = "hardening-k8s-node";

  nodes.machine = {
    imports = [ self.nixosModules.k8s-node ];
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")

    # Le profil k8s-node doit autoriser le forwarding IP et conserver le durcissement noyau
    assert machine.succeed("sysctl -n net.ipv4.ip_forward").strip() == "1"
    assert machine.succeed("sysctl -n net.ipv6.conf.all.forwarding").strip() == "1"
    assert machine.succeed("sysctl -n net.ipv4.conf.all.rp_filter").strip() == "2"
    assert machine.succeed("sysctl -n kernel.kptr_restrict").strip() == "2"
    assert machine.succeed("sysctl -n fs.protected_fifos").strip() == "2"

    # Le pare-feu ne doit pas activer nixos-fw-rpfilter (incompatible Cilium eBPF veth)
    assert "nixos-fw-rpfilter" not in machine.succeed("iptables -t mangle -S")
  '';
}
