# system-hardening

Bibliothèque centrale de durcissement système conforme aux référentiels **ANSSI BP-028 (v2.0)** et **CIS Benchmark**, conçue pour être consommée par l'ensemble des projets d'infrastructure et postes de travail.

## Architecture hybride (Source de vérité unique)

- **`nix/` (Nix Flake)** : modules NixOS atomiques (`default.nix` / `config.nix`), profils clés-en-main (`baseline`, `workstation`, `server`, `k8s-node`, `high-security`), module Home Manager (`firefox`), helpers `lib`, et tests VM (`pkgs.testers.runNixOSTest`).
- **`ansible/` (Collection `qsw.hardening`)** : rôles multi-OS (**Debian 12/13**, **Ubuntu 22.04/24.04**, **FreeBSD 14/15**) alignés sur la même matrice de conformité, consommables via `requirements.yml` ou Packer.
- **`docs/`** : matrice de conformité unifiée et guides d'intégration.

> [!IMPORTANT]
> Ce dépôt est **100 % générique et agnostique**. Aucune donnée, clé, certificat interne ou agent propriétaire d'entreprise ne doit y être commité.

## Intégration rapide

### NixOS (Flake input)

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hardening = {
      url = "github:q-sw/system-hardening";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, hardening, ... }: {
    nixosConfigurations.my-host = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        hardening.nixosModules.workstation
        {
          hardening.sysctl.rpFilter = 2; # Surcharge locale sans mkForce
        }
      ];
    };
  };
}
```

Voir [docs/nixos-usage.md](./docs/nixos-usage.md) pour tous les profils et options.

### Ansible (Collection Git)

```yaml
# requirements.yml
collections:
  - name: https://github.com/q-sw/system-hardening.git#/ansible
    type: git
    version: main # Remplacer par un tag semver (ex: v0.1.0)
```

Voir [docs/ansible-usage.md](./docs/ansible-usage.md) pour les rôles multi-OS Linux et FreeBSD.

## Validation locale

```bash
nix develop .#nixos    # Outils Nix (nixfmt, statix, deadnix)
nix develop .#ansible  # Outils Ansible (ansible-core, ansible-lint, yamllint)
make validate          # Lint + évaluation pure sans build
```

## Contribution

Voir [CONTRIBUTING.md](./CONTRIBUTING.md) pour les règles de contribution, conventions de nommage, workflow Git et validations attendues (et [AGENT.md](./AGENT.md) pour les directives spécifiques aux agents IA).
