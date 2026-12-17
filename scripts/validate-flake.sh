#!/usr/bin/env bash
# ==============================================================================
# validate-flake.sh : Validation statique et évaluation pure du Flake Nix
# ==============================================================================
set -euo pipefail

STRICT_MODE=0
NO_EVAL=0
for arg in "$@"; do
  case "$arg" in
    --strict) STRICT_MODE=1 ;;
    --no-eval) NO_EVAL=1 ;;
  esac
done

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info()    { echo -e "${BLUE}[INFO] $*${NC}"; }
log_success() { echo -e "${GREEN}[OK]   $*${NC}"; }
log_warn()    { echo -e "${YELLOW}[WARN] $*${NC}"; }
log_error()   { echo -e "${RED}[ERR]  $*${NC}"; }

if [[ ! -f "flake.nix" ]]; then
  log_error "Aucun fichier flake.nix trouvé dans $(pwd)."
  exit 1
fi

# 1. Formatage nixfmt
if command -v nixfmt >/dev/null 2>&1; then
  log_info "1/4. Vérification du formatage (nixfmt)..."
  mapfile -t nix_files < <(git ls-files '*.nix')
  if [[ ${#nix_files[@]} -gt 0 ]]; then
    if nixfmt --check "${nix_files[@]}"; then
      log_success "Formatage Nix conforme."
    else
      if [[ "$STRICT_MODE" -eq 1 ]]; then
        log_error "Échec nixfmt en mode strict."
        exit 1
      fi
      log_warn "Fichiers Nix à reformater (lancez 'make fmt')."
    fi
  fi
else
  log_warn "1/4. nixfmt non détecté, étape ignorée."
fi

# 2. Analyse statique statix
if command -v statix >/dev/null 2>&1; then
  log_info "2/4. Analyse statique (statix)..."
  if statix check; then
    log_success "Analyse statix validée."
  else
    if [[ "$STRICT_MODE" -eq 1 ]]; then
      log_error "Statix a détecté des problèmes en mode strict."
      exit 1
    fi
    log_warn "Avertissements statix détectés."
  fi
else
  log_warn "2/4. statix non détecté, étape ignorée."
fi

# 3. Code mort deadnix
if command -v deadnix >/dev/null 2>&1; then
  log_info "3/4. Détection de variables mortes (deadnix)..."
  if deadnix -L -f; then
    log_success "Aucun code mort détecté."
  else
    if [[ "$STRICT_MODE" -eq 1 ]]; then
      log_error "Deadnix a détecté des liaisons inutilisées en mode strict."
      exit 1
    fi
    log_warn "Code mort détecté par deadnix."
  fi
else
  log_warn "3/4. deadnix non détecté, étape ignorée."
fi

if [[ "$NO_EVAL" -eq 1 ]]; then
  log_success "Validation statique terminée (--no-eval)."
  exit 0
fi

# 4. Évaluation pure Flake
log_info "4/4. Évaluation pure du Flake (nix flake check --no-build)..."
nix flake check --no-build
log_success "nix flake check --no-build validé."

SYS=$(nix eval --raw --impure --expr 'builtins.currentSystem' 2>/dev/null || echo 'x86_64-linux')

for profile in baseline workstation server k8s-node high-security; do
  if nix eval ".#nixosConfigurations.eval-${profile}.config.system.build.toplevel.drvPath" --raw >/dev/null 2>&1; then
    log_success "  - Profil NixOS 'eval-${profile}' évalué."
  fi
done

for sh in default nixos ansible; do
  if nix eval ".#devShells.${SYS}.${sh}.drvPath" --raw >/dev/null 2>&1; then
    log_success "  - devShell '${sh}' évalué."
  fi
done

log_success "Toutes les validations ont réussi."
