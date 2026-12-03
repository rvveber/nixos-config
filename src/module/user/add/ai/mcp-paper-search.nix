# Provides focused academic discovery through the shared MCP gateway.
{
  lib,
  pkgs,
  ...
}: let
  server = pkgs.callPackage ../../../../packages/paper-search.nix {};
in {
  imports = [../application/mcp-gateway.nix];

  services.mcpGateway.servers.paper-search = {
    command = lib.getExe server;
    # Downloading belongs to paper-retrieve; reading belongs to pdf.
    disabledTools = [
      "download_arxiv"
      "download_base"
      "download_biorxiv"
      "download_citeseerx"
      "download_crossref"
      "download_dblp"
      "download_doaj"
      "download_hal"
      "download_iacr"
      "download_medrxiv"
      "download_openaire"
      "download_openalex"
      "download_pubmed"
      "download_scihub"
      "download_semantic"
      "download_ssrn"
      "download_with_fallback"
      "download_zenodo"
      "read_arxiv_paper"
      "read_base_paper"
      "read_biorxiv_paper"
      "read_citeseerx_paper"
      "read_crossref_paper"
      "read_dblp_paper"
      "read_doaj_paper"
      "read_hal_paper"
      "read_iacr_paper"
      "read_medrxiv_paper"
      "read_openaire_paper"
      "read_openalex_paper"
      "read_pubmed_paper"
      "read_semantic_paper"
      "read_ssrn_paper"
      "read_zenodo_paper"
    ];
  };
}
