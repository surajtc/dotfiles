{
  inputs,
  pkgs,
  ...
}: let
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in {
  home.packages = [
    pkgs.skills
    pkgs.bubblewrap
    agents.codex
    agents.claude-code
    agents.pi
    agents.herdr
  ];
}
