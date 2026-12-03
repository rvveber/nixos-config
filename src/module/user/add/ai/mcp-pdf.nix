# Provides native local and remote PDF analysis through the shared MCP gateway.
{
  config,
  lib,
  pkgs,
  ...
}: let
  server = pkgs.callPackage ../../../../packages/pdf-mcp.nix {};
  cacheDirectory = "${config.xdg.cacheHome}/pdf-mcp";
in {
  imports = [../application/mcp-gateway.nix];

  xdg.configFile."pdf-mcp/config.toml".text = ''
    [paths]
    allow = ["/tmp/mcp-pdf-pdfs/**"]
  '';

  services.mcpGateway.servers.pdf = {
    command = lib.getExe server;
    environment = {
      FASTEMBED_CACHE_PATH = "${cacheDirectory}/fastembed";
      PDF_MCP_CACHE_DIR = cacheDirectory;
      PDF_MCP_UPDATE_CHECK = "false";
    };
  };
}
