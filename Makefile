.DEFAULT_GOAL := help

.PHONY: help fmt lint eval check test-nix test-ansible validate update

help: ## Affiche les cibles disponibles
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

fmt: ## Formate tous les fichiers Nix avec nixfmt
	@git ls-files '*.nix' | xargs -r nixfmt

lint: ## Exécute les linters Nix (nixfmt, statix, deadnix) et Ansible (yamllint, ansible-lint)
	@./scripts/validate-flake.sh --strict --no-eval
	@if command -v yamllint >/dev/null 2>&1; then yamllint -c .yamllint.yaml ansible/; fi
	@if command -v ansible-lint >/dev/null 2>&1; then (cd ansible && ansible-lint); fi

eval: ## Évalue les profils NixOS et devShells sans compilation lourde
	@./scripts/validate-flake.sh --strict

check: ## Lance nix flake check --no-build
	@nix flake check --no-build

test-nix: ## Exécute les tests VM NixOS (pkgs.testers.runNixOSTest)
	@nix flake check

test-ansible: ## Valide la syntaxe de la collection et des playbooks Ansible
	@if command -v ansible-playbook >/dev/null 2>&1; then \
		ANSIBLE_COLLECTIONS_PATH="$(CURDIR)/..:$$ANSIBLE_COLLECTIONS_PATH" \
		for pb in ansible/playbooks/*.yml; do \
			ansible-playbook --syntax-check "$$pb"; \
		done; \
	else \
		echo "ansible-playbook non disponible (utilisez 'nix develop .#ansible')"; \
		exit 1; \
	fi

validate: lint eval ## Validation complète (lint + eval)

update: ## Met à jour flake.lock
	@nix flake update
