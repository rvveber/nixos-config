# Enables Claude Code and registers the shared MCP gateway with it.
{
  config,
  lib,
  ...
}: let
  gateway = config.services.mcpGateway;
in {
  imports = [./mcp-gateway.nix];

  programs.claude-code = {
    enable = true;
    mcpServers = lib.mkIf (gateway.servers != {}) {
      # Short name: it prefixes every tool name the model sees.
      m = {
        type = "stdio";
        inherit (gateway) command;
      };
    };
  };
}
