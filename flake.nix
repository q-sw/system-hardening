{
  description = "Bibliothèque centrale de durcissement système (ANSSI BP-028 / CIS) — Modules NixOS & Collection Ansible";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      mkEvalConfig =
        profileModule:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            profileModule
            {
              fileSystems."/" = {
                device = "/dev/sda1";
                fsType = "ext4";
              };
              boot.loader.systemd-boot.enable = true;
              networking.hostName = "hardening-eval";
              users.users.admin = {
                isNormalUser = true;
                extraGroups = [ "wheel" ];
                openssh.authorizedKeys.keys = [
                  "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMockEvalKeyForFlakeValidationOnly eval@local"
                ];
              };
              system.stateVersion = "25.11";
            }
          ];
        };
    in
    {
      # 1. Modules NixOS réutilisables (atomiques + profils clés-en-main)
      nixosModules = {
        default = import ./nix/modules/system;
        baseline = import ./nix/profiles/baseline.nix;
        workstation = import ./nix/profiles/workstation.nix;
        server = import ./nix/profiles/server.nix;
        k8s-node = import ./nix/profiles/k8s-node.nix;
        high-security = import ./nix/profiles/high-security.nix;
      };

      # 2. Modules Home Manager
      homeManagerModules = {
        default = import ./nix/modules/home;
        firefox = import ./nix/modules/home/firefox;
      };

      # 3. Fonctions pures utilitaires (Disko LUKS2 Argon2id, sysctl helpers)
      lib = import ./nix/lib { inherit (nixpkgs) lib; };

      # 4. Configurations d'évaluation pure (sans matériel réel)
      nixosConfigurations = {
        eval-baseline = mkEvalConfig self.nixosModules.baseline;
        eval-workstation = mkEvalConfig self.nixosModules.workstation;
        eval-server = mkEvalConfig self.nixosModules.server;
        eval-k8s-node = mkEvalConfig self.nixosModules.k8s-node;
        eval-high-security = mkEvalConfig self.nixosModules.high-security;
      };

      # 5. Environnements de développement isolés
      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = import ./shells/default { inherit pkgs; };
          nixos = import ./shells/nixos { inherit pkgs; };
          ansible = import ./shells/ansible { inherit pkgs; };
        }
      );

      # 6. Formateur officiel
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);

      # 7. Tests d'intégration VM NixOS
      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          test-baseline = import ./nix/tests/baseline.nix { inherit pkgs self; };
          test-server = import ./nix/tests/server.nix { inherit pkgs self; };
          test-k8s-node = import ./nix/tests/k8s-node.nix { inherit pkgs self; };
        }
      );
    };
}
