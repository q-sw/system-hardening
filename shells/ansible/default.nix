{ pkgs }:

pkgs.mkShell {
  name = "system-hardening-ansible";

  packages = with pkgs; [
    git
    ansible
    ansible-lint
    yamllint
    shellcheck
    python3
  ];
}
