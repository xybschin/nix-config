.DEFAULT_GOAL := nixos

CONFIG_ROOT := "$(shell git rev-parse --show-toplevel)"
host ?= $(shell hostname)

# Precedence: with= arg > .feature-overrides (gitignored, persists) > host default.
with ?=
CODING_AGENTS = "$(strip $(if $(with),$(with),$(shell cat $(CONFIG_ROOT)/.feature-overrides 2>/dev/null)))"

submodules:
	git submodule update --recursive --remote

nixos: write-flake
	CONFIG_ROOT=$(CONFIG_ROOT) CODING_AGENTS=$(CODING_AGENTS) NIXPKGS_ALLOW_UNFREE=1 nixos-rebuild switch --sudo --impure --flake .#$(host)

nixos-remote: submodules write-flake
	@test -n "$(target)" || { echo "usage: make nixos-remote host=<name> target=<address>"; exit 1; }
	CONFIG_ROOT=$(CONFIG_ROOT) CODING_AGENTS=$(CODING_AGENTS) NIXPKGS_ALLOW_UNFREE=1 nixos-rebuild switch --impure --flake .#$(host) --target-host root@$(target)

nixos-install: submodules
	./scripts/nixos-install.sh "$(host)" "$(target)"

darwin: submodules write-flake
	CONFIG_ROOT=$(CONFIG_ROOT) CODING_AGENTS=$(CODING_AGENTS) NIXPKGS_ALLOW_UNFREE=1 darwin-rebuild switch --impure --flake .#$(host)

up: submodules
	nix flake update
	git add flake.lock ./config/home/_global/nvim/config
	git commit -m "chore: bump dependencies and update submodules"

# No CONFIG_ROOT or --impure: this output evaluates purely.
write-flake:
	nix run .#write-flake

.PHONY: submodules nixos nixos-remote nixos-install darwin up write-flake clean-all

clean-all:
	sudo nix-collect-garbage -d
	nix-store --optimise
	rm -f result result-*
