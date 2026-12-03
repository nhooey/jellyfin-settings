{
  description = "jellyfin-settings dev-shell skill set — an isolated sub-flake invoked at RUNTIME by the root devShell, never a root input. It takes agent-skills-nixpkgs' `applications` combination plus the Python skill, and those sources live only in THIS flake's lock, so the root flake stays a leaf with zero skill inputs and transitive consumers never drag the skill mesh in.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    # `agent-skills-nix` is the builder library, not a skill — it provides
    # `mkDevshellSkillsFlake`.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Every input below this divider is a skill source.

    # agent-skills-nixpkgs' `applications` combination, the skill set this repository
    # shares with the rest of its family.
    agent-skills-nixpkgs-combinations = {
      url = "github:nhooey/agent-skills-nixpkgs?dir=sources/combinations";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Python style. This repository is Python-first, and the rest of the
    # applications family doesn't use Python.
    python-skills = {
      url = "github:nhooey/python-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      ...
    }@inputs:
    agent-skills-nix.lib.mkDevshellSkillsFlake {
      inherit nixpkgs;
      systems = import inputs.systems;
      name = "jellyfin-settings-skills";
      sources = [
        { source = inputs.agent-skills-nixpkgs-combinations.combinations.applications; }
        {
          # The package in src/ and its tests are Python.
          source = inputs.python-skills;
          skills = [ "python-hygiene-functional-style" ];
        }
      ];
    };
}
