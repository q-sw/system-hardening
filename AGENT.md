# Directives d'ingénierie — `system-hardening`

## Principes directeurs

1. **Zéro secret, zéro spécificité organisationnelle** : ce dépôt est public/générique. Aucun token, CA interne, IP privée d'entreprise ou agent propriétaire n'est autorisé.
2. **Séparation stricte NixOS (`default.nix` / `config.nix`)** :
   - `default.nix` déclare uniquement les options typées sous `options.hardening.<domaine>.*` avec descriptions explicites, puis `imports = [ ./config.nix ];`.
   - `config.nix` conditionne toute configuration sous `lib.mkIf cfg.enable` et utilise `lib.mkDefault` pour permettre la surcharge locale dans les dépôts consommateurs.
3. **Compatibilité multi-releases `nixpkgs`** : ne pas utiliser d'options spécifiques à une seule release `nixos-unstable` sans garde ou fallback ; les consommateurs utilisent `nixos-25.11`, `nixos-26.05` et `nixos-unstable`.
4. **Standards stricts des rôles Ansible (`ansible/roles/<role>/`)** :
   - Variables surchargeables dans `defaults/main/{common,linux,freebsd}.yml` (`common.yml` uniquement pour le commun) ; constantes OS internes (paquets, chemins, services, groupes) dans `vars/{linux,freebsd}.yml`.
   - **Jamais** de `copy.content` inline : utiliser `files/` (statique) ou `templates/*.j2` (paramétré).
   - **Jamais** de `block:` dans `tasks/` : `tasks/main.yml` est un routeur pur (`assert` OS supporté → `include_vars` → `include_tasks` vers `common.yml`, `linux.yml`, `freebsd.yml`), y compris pour les rôles Linux-only.
   - Préfixer toutes les variables par `<nom_du_role>_`, utiliser uniquement `ansible.builtin.*` (FQCN), extension `.yml`.
5. **Parité NixOS ↔ Ansible** : toute nouvelle règle de durcissement ajoutée à un module NixOS ou à un rôle Ansible doit être reflétée dans `docs/compliance-matrix.md`.
6. **Validation obligatoire avant commit** : `nixfmt`, `statix`, `deadnix`, `nix flake check --no-build`, `yamllint` et `ansible-lint` (profil `production`).
7. **Commits atomiques** au format Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`).
