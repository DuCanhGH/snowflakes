{ pkgs, ... }:
{
  mcp = (pkgs.formats.json { }).generate "mcp-servers.json" {
    mcpServers = {
      svelte.url = "https://mcp.svelte.dev/mcp";
      exa.url = "https://mcp.exa.ai/mcp";
    };
  };
}
