# nix-config

Declarative configuration for personal hosts (NixOS, nix-darwin, Home Manager), composed from named aspects.

## Language

**Aspect**:
A named feature registered under `my.aspects.<name>`, holding one module per class it applies to (`nixos`, `darwin`, `homeManager`) and the aspects it `includes`. One aspect is one feature, whichever classes it spans.
_Avoid_: Feature module, profile, role, plugin

**Class**:
The kind of configuration an aspect's module is written against: `nixos`, `darwin` or `homeManager`. A host resolves its aspect once per class.
_Avoid_: Kind, type, platform

**Include**:
An aspect listed in another aspect's `includes`, pulled in for whichever classes it defines. Membership lives in the including aspect, not in the host.
_Avoid_: Import (that is the module-system list it resolves to), dependency

**Host**:
A machine declared under `my.hosts.<name>` with its system, user, and the one aspect it is built from.
_Avoid_: Node, machine config

## Self-hosted

**Self-hosted stack**:
The VPN endpoint, DNS, reverse proxy and containers a machine runs for its own trusted devices, included as one aspect.
_Avoid_: infra (that is only the container bridge network), homelab, VPS stack

## Atlas networking

**Infra network**:
The container bridge on atlas whose containers have fixed IPs and are routed to directly by the host firewall and VPN clients.
_Avoid_: Podman network, docker network, br-infra (that is only the bridge interface)

**Infra service**:
A container on the infra network, declared once with its IP and the ports VPN clients may reach.
_Avoid_: Container entry, backend

**VPN ingress**:
The set of ports of an infra service that VPN clients are allowed to reach.
_Avoid_: Forward rule (that is how it is enforced), exposed ports

## WireGuard

**Peer**:
A device or router allowed to connect to the atlas WireGuard server, with its own tunnel address, public key and preshared key.
_Avoid_: Client (that is the config a peer imports), device

**Peer registry**:
The JSON file listing every peer, read by the WireGuard server.
_Avoid_: Peers file, wg-peers

**Tunnel address**:
The address a peer has inside the WireGuard subnet.
_Avoid_: VPN IP, client IP

## Desktop

**Monitor profile**:
A named monitor layout (dual, left, right, ultrawide, single: which outputs are on, their modes and positions, and which workspaces live where) written in fenris's `monitors.lua` and switched at runtime with `monitor-config`.
_Avoid_: Monitor config, display setup, layout preset

**Active profile**:
The monitor profile recorded in the per-machine state file; `dual` when none is recorded.
_Avoid_: Current monitor, selected layout

**Lock output**:
The enabled output of the active monitor profile with the smallest position, leftmost in the layout, where the lock screen's clock and password field render while every enabled output draws its own hyprpaper wallpaper.
_Avoid_: Primary monitor, lock screen monitor, main display

**Gaming workspace**:
The workspace gaming happens on, always 10 (the `gamingWorkspace` module arg): gapless wherever a profile pins it, bound to `SUPER + g`, and shown with the G mark in the bar.
_Avoid_: Game workspace

## Theme

**Koda palette**:
The named colours of the upstream koda.nvim dark theme (`fg`, `dim`, `line`, `comment`, `danger`, …) that every desktop and terminal tool takes its colours from, by name rather than by hex or base16 slot. The Stylix scheme is derived from it, so the two cannot disagree.
_Avoid_: Theme colours, base16 slot, scheme

**Slot mapping**:
Which palette name each of the sixteen base16 slots is projected from. The projection is lossy and one-way: twelve names, among them `fg`, reach no slot at all, so a tool that needs one of those takes it from the palette by name.
_Avoid_: Base16 scheme (that is the projection's result), colour mapping

**Surface role**:
The part a colour plays on a desktop surface — `text`, `border`, `accent`, `wash` — rather than which palette name or base16 slot it happens to be. Every desktop surface takes its colours by role and renders them in its own format. A colour only one surface needs is not a role: that surface reads it from the Koda palette by name.
_Avoid_: Semantic colour, token, theme variable

**Derived tint**:
A colour with no name in the koda palette, such as a diff background or a panel shade, computed from palette colours at a fixed ratio rather than written as a hex.
_Avoid_: Extra colour, custom shade

## Coding agents

**Coding agent**:
An AI CLI assistant (claude, copilot, opencode) whose binary and configuration the coding-agents feature manages for a host.
_Avoid_: AI tool, LLM client

**Agent set**:
The list of coding agents a host gets, declared as `my.coding-agents.agents` and overridden per rebuild by `CODING_AGENTS` — `make ... with=...` wins, else the gitignored `.feature-overrides` file, else the host default; `none` selects an agent-less machine.
_Avoid_: with arg, feature flags, enable list

**Rolling release**:
A package whose newest upstream release is resolved while the configuration is evaluated rather than pinned in nixpkgs — claude-code follows Anthropic's release feed, so every rebuild lands on the current release. `CLAUDE_CODE_VERSION` pins it.
_Avoid_: auto-update, latest version, unpinned package
