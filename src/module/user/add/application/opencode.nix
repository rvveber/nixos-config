# Enables OpenCode with language-server diagnostics and semantic LSP queries,
# and registers the shared MCP gateway with it.
{
  config,
  lib,
  ...
}: let
  gateway = config.services.mcpGateway;
in {
  imports = [./mcp-gateway.nix];

  programs.opencode = {
    enable = true;
    settings = {
      lsp = true;
      permission.lsp = "allow";
      mcp = lib.mkIf (gateway.servers != {}) {
        # Short name: it prefixes every tool name the model sees.
        m = {
          type = "local";
          command = [gateway.command];
          enabled = true;
        };
      };
    };
  };

  home.sessionVariables.OPENCODE_EXPERIMENTAL_LSP_TOOL = "true";
}
