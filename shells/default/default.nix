{ pkgs }:

pkgs.mkShell {
  name = "system-hardening-default";

  packages = with pkgs; [
    git
    gnumake
    jq
    nixfmt
    statix
    deadnix
    ansible
    ansible-lint
    yamllint
    shellcheck
    pre-commit
    gitleaks
  ];
}
