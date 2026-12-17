# Guide de Contribution — `system-hardening`

Merci de contribuer à **`system-hardening`** ! Ce guide définit les règles et le workflow pour maintenir une bibliothèque de durcissement système fiable, reproductible et conforme aux référentiels **ANSSI BP-028 (v2.0)** et **CIS Benchmark**.

---

## 1. Règles d'or (Sécurité & Périmètre)

- **100 % générique et agnostique** : ce dépôt est public. **Aucun** secret, clé privée, certificat interne d'entreprise, adresse IP privée spécifique ou agent propriétaire (EDR, VPN d'entreprise, etc.) ne doit y être introduit.
- **Surchargeabilité sans friction** : les consommateurs doivent pouvoir surcharger n'importe quel réglage par défaut sans recourir à `lib.mkForce` (côté NixOS) ni réécrire les tâches (côté Ansible).
- **Source de vérité unique** : tout ajout ou modification de contrôle de sécurité (NixOS ou Ansible) doit être reflété dans [docs/compliance-matrix.md](./docs/compliance-matrix.md).

---

## 2. Prérequis & Environnement de développement

Le dépôt utilise **Nix Flakes** (et `direnv` via `.envrc`) pour garantir exactement les mêmes outils en local et en CI :

```bash
# Environnement complet (Nix + Ansible + linters + gitleaks)
nix develop

# Ou environnements ciblés plus légers
nix develop .#nixos
nix develop .#ansible
```

Installer les hooks `pre-commit` (inclut `gitleaks`, `nixfmt`, `statix`, `deadnix`, `yamllint`, `ansible-lint`, `shellcheck`) :

```bash
pre-commit install
```

---

## 3. Workflow Git & Pull Requests

1. **Toujours travailler sur une branche dédiée** depuis `main` (la branche `main` est protégée, pas de push direct ni de force-push) :
   ```bash
   # En mode worktree (convention ~/dev)
   git worktree add feat-mon-controle -b feat/mon-controle

   # Ou en clone classique
   git checkout -b feat/mon-controle
   ```
2. **Commits atomiques au format Conventional Commits** :
   - `feat(nix): add lanzaboote secure boot module`
   - `feat(ansible): add rhel support to sysctl role`
   - `fix(nix): correct ipv6 egress rule ordering in firewall`
   - `docs: update anssi bp-028 compliance matrix`
   - `test(nix): add vm compliance check for high-security profile`
   - `chore: update flake.lock`
3. **Ouvrir une Pull Request** décrivant :
   - Le contrôle ANSSI / CIS visé (ou le bug corrigé).
   - L'impact éventuel sur les profils existants (`baseline`, `workstation`, `server`, `k8s-node`, `high-security`) et les cibles OS Ansible.
   - Les validations exécutées.

---

## 4. Standards d'ingénierie

### 4.1 Modules NixOS (`nix/`)

- **Découpage strict `default.nix` / `config.nix`** pour chaque module dans `nix/modules/system/<domaine>/` :
  - `default.nix` déclare uniquement les options typées (`lib.types.*`) avec `description`, sous `options.hardening.<domaine>.*`, puis `imports = [ ./config.nix ];`.
  - `config.nix` conditionne toute implémentation sous `lib.mkIf cfg.enable`.
- **Hiérarchie de priorités** (ne jamais utiliser `lib.mkForce` dans un module ou un profil) :
  - `lib.mkOverride 1200` : profil socle (`baseline.nix`).
  - `lib.mkOverride 1100` : profils primaires (`workstation.nix`, `server.nix`).
  - `lib.mkOverride 1050` : profils spécialisés (`k8s-node.nix`, `high-security.nix`).
  - `lib.mkDefault` (1000) : valeurs par défaut des modules atomiques (ou `lib.mkOverride 900` uniquement pour primer sur un `mkDefault` interne de `nixpkgs`, comme `boot.kernel.sysctl`).
  - Priorité standard (`100`) : réservée aux machines consommatrices.
- **Compatibilité multi-releases `nixpkgs`** : éviter les options spécifiques à `nixos-unstable` sans garde, afin de supporter les consommateurs sur `nixos-25.11`, `nixos-26.05` et `nixos-unstable`.
- **Dépendances optionnelles** : ne pas ajouter d'inputs Flake lourds (`disko`, `sops-nix`, `impermanence`) dans `flake.nix` ; vérifier leur présence chez le consommateur via `options ? <attr>`.
- **Tests** : tout nouveau comportement critique doit être couvert dans `nix/tests/` (`pkgs.testers.runNixOSTest`).

### 4.2 Collection Ansible `qsw.hardening` (`ansible/`)

- **Zéro dépendance Galaxy externe** : utiliser uniquement les modules `ansible.builtin.*` avec leur nom pleinement qualifié (FQCN).
- **Découpage strict par famille d'OS (`linux.yml` / `freebsd.yml`)** :
  - **Variables surchargeables (`defaults/main/`)** : utiliser le répertoire natif `defaults/main/` découpé en `common.yml` (uniquement le commun), `linux.yml` et `freebsd.yml` (conserve la précédence la plus basse pour rester 100 % surchargeable via `group_vars`/`host_vars`).
  - **Constantes OS internes (`vars/`)** : placer les chemins, noms de paquets, services et groupes propriétaire dans `vars/linux.yml` et `vars/freebsd.yml` (chargés par `include_vars`).
  - **Tâches (`tasks/`)** : **interdiction d'utiliser `block:`**. `tasks/main.yml` sert exclusivement de routeur uniforme (y compris pour les rôles Linux-only) :
    1. `ansible.builtin.assert` explicite sur l'OS supporté (échec immédiat plutôt qu'un skip silencieux).
    2. `ansible.builtin.include_vars` vers `linux.yml` / `freebsd.yml`.
    3. `ansible.builtin.include_tasks` vers `common.yml` (si tâches communes) et/ou `linux.yml` / `freebsd.yml`.
- **Séparation logique / contenu (zéro `copy.content` inline)** :
  - Tout fichier purement statique va dans `files/` (`ansible.builtin.copy` avec `src:`).
  - Tout fichier paramétré ou conditionnel va dans `templates/*.j2` (`ansible.builtin.template`).
- **Convention de nommage stricte (`ansible-lint` profil `production`)** :
  - Toutes les variables d'un rôle (dans `defaults/main/`, `vars/`, `tasks/`, `templates/`, `register:`) doivent être préfixées par `<nom_du_role>_` (ex. `ssh_port`, `sysctl_rp_filter`, `firewall_pf_interfaces`).
  - Conserver l'extension `.yml` (standard Ansible Galaxy).
- **Validation des fichiers sensibles** : utiliser `validate:` sur les tâches critiques (`sshd -t -f %s`, `visudo -cf %s`, `doas -C %s`, `nft -c -f %s`, `pfctl -nf %s`) et toujours citer les modes octaux (`"0600"`, `"0440"`).
- **Changelog** : documenter les évolutions notables dans `ansible/changelogs/changelog.yaml`.

---

## 5. Checklist de validation avant PR

Toutes ces commandes doivent passer sans erreur ni avertissement :

```bash
# 1. Validation Nix (formatage, statix, deadnix, eval des 5 profils + checks)
nix develop .#nixos --command ./scripts/validate-flake.sh --strict

# 2. Validation Ansible, YAML et Shell (ansible-lint profil production)
nix develop .#ansible --command bash -c "shellcheck scripts/*.sh && yamllint -c .yamllint.yaml ansible/ && (cd ansible && ansible-lint)"

# 3. (Optionnel / CI) Tests VM NixOS complets
nix flake check
```

---

## 6. Versionnage & Releases

Le dépôt suit **Semantic Versioning (`vMAJOR.MINOR.PATCH`)** :
- `PATCH` : correctifs sans changement d'interface (bugfix sysctl, typo, doc).
- `MINOR` : nouveaux modules/rôles, nouvelles options rétrocompatibles, nouveaux profils.
- `MAJOR` : renommage/suppression d'options ou changement de comportement par défaut cassant.

Mettre à jour la version dans `ansible/galaxy.yml` et `ansible/changelogs/changelog.yaml` avant de créer le tag Git correspondant (`git tag -a vX.Y.Z -m "Release vX.Y.Z"`).
