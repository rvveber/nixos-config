# Registers the shared MCP gateway with Antigravity through its global MCP
# configuration, which this module owns entirely.
{
  config,
  lib,
  pkgs,
  ...
}: let
  gateway = config.services.mcpGateway;
in {
  imports = [./mcp-gateway.nix];

  home.packages = [
    pkgs.antigravity-cli
    pkgs.antigravity-acp
  ];

  home.file.".gemini/config/mcp_config.json" = lib.mkIf (gateway.servers != {}) {
    # Antigravity creates an empty file on first start.
    force = true;
    text = builtins.toJSON {
      # Short name: it prefixes every tool name the model sees.
      mcpServers.m.command = gateway.command;
    };
  };
}
