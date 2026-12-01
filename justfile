set shell := ["zsh", "-c"]

# List available commands
default:
    @just --list

# Update every shared input (the only place versions should be bumped)
up:
    nix flake update

# Update one shared input, e.g. `just upp nixpkgs`
upp +input:
    nix flake update {{ input }}

repl:
    nix repl -f flake:nixpkgs

# Show the resolved pins
status:
    nix flake metadata

# Verify the flake still evaluates
check:
    nix flake check --no-build
