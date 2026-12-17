{ pkgs }:

pkgs.mkShell {
  name = "system-hardening-nixos";

  packages = with pkgs; [
    git
    nixfmt
    statix
    deadnix
    jq
  ];
}
