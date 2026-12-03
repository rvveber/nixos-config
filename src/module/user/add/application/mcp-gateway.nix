# Aggregates declarative stdio MCP servers behind one stdio command.
#
# The gateway knows nothing about its consumers: harness modules launch
# `services.mcpGateway.command` as an ordinary stdio server. Stdio needs no
# network endpoint and no credentials, and every harness session gets its own
# isolated backend processes.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.services.mcpGateway;
  absolutePath = lib.types.addCheck lib.types.nonEmptyStr (lib.hasPrefix "/");

  # FastMCP 3 does not support the MCP 2 SDK yet; nixpkgs marks that pairing broken.
  pythonWithMcp1 = pkgs.python3.override {
    self = pythonWithMcp1;
    packageOverrides = _: super: {mcp = super.mcp_1;};
  };
  python = pythonWithMcp1.withPackages (pythonPackages:
    [pythonPackages.fastmcp-slim]
    ++ pythonPackages.fastmcp-slim.optional-dependencies.client
    ++ pythonPackages.fastmcp-slim.optional-dependencies.server);

  serverConfiguration = (pkgs.formats.json {}).generate "mcp-gateway.json" {
    mcpServers =
      lib.mapAttrs
      (_: server:
        {
          inherit (server) command args;
          env = server.environment;
        }
        // lib.optionalAttrs (server.workingDirectory != null) {
          cwd = server.workingDirectory;
        })
      cfg.servers;
  };
  disabledTools = lib.flatten (
    lib.mapAttrsToList
    (name: server: map (tool: "${name}_${tool}") server.disabledTools)
    cfg.servers
  );

  gatewayScript = pkgs.writeText "mcp-gateway.py" ''
    import json
    from fastmcp import FastMCP

    with open("${serverConfiguration}") as f:
        config = json.load(f)

    proxy = FastMCP.as_proxy(config)
    disabled = ${builtins.toJSON disabledTools}
    if disabled:
        proxy.disable(names=set(disabled))

    proxy.run(show_banner=False)
  '';
in {
  options.services.mcpGateway = {
    servers = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          command = lib.mkOption {
            type = absolutePath;
            description = "Absolute path to the stdio MCP server executable.";
          };
          args = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
            description = "Arguments passed to the MCP server executable.";
          };
          environment = lib.mkOption {
            type = lib.types.attrsOf lib.types.str;
            default = {};
            description = "Environment added to the server process.";
          };
          workingDirectory = lib.mkOption {
            type = lib.types.nullOr absolutePath;
            default = null;
            description = "Optional working directory for the server process.";
          };
          disabledTools = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
            description = "Tool names (unprefixed) to hide from this server.";
          };
        };
      });
      default = {};
      description = "Stdio MCP servers mounted under their attribute names.";
    };

    command = lib.mkOption {
      type = absolutePath;
      readOnly = true;
      description = ''
        Stdio MCP server exposing every entry of `servers`. Harnesses launch
        it directly. It fails to start while `servers` is empty, so consumers
        should only register it when `servers` is not empty.
      '';
    };
  };

  config.services.mcpGateway.command = toString (pkgs.writeShellScript "mcp-gateway" ''
    exec ${python}/bin/python3 ${gatewayScript}
  '');
}
