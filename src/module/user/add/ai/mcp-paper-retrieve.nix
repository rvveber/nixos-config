# Provides scholarly document retrieval through the shared MCP gateway.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.services.mcpPaperRetrieve;
  retrieval = pkgs.callPackage ../../../../packages/libgen-mcp.nix {};
  launchRetrieval = pkgs.writeShellApplication {
    name = "mcp-paper-retrieve";
    runtimeInputs = [pkgs.coreutils];
    text = ''
      annas_key_file=${lib.escapeShellArg cfg.annasKeyFile}
      if [ -s "$annas_key_file" ]; then
        ANNAS_KEY="$(tr -d '\r\n' < "$annas_key_file")"
        if [ -n "$ANNAS_KEY" ]; then
          export ANNAS_KEY
        fi
      fi
      exec ${lib.getExe retrieval} "$@"
    '';
  };
in {
  imports = [../application/mcp-gateway.nix];

  options.services.mcpPaperRetrieve.annasKeyFile = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "Optional file containing an Anna's Archive API key.";
  };

  config.services.mcpGateway.servers.paper-retrieve = {
    command =
      if cfg.annasKeyFile == null
      then lib.getExe retrieval
      else lib.getExe launchRetrieval;
    environment = {
      LIBGEN_MCP_REMOTE_DOWNLOADS = "false";
      LIBGEN_MCP_SERVER_FETCH = "true";
      LIBGEN_MCP_CONFIRM_DOWNLOADS = "false";
    };
    # Paper discovery belongs to paper-search; reading belongs to pdf.
    disabledTools = [
      "get_details"
      "read"
      "search"
    ];
  };
}
