# frozen_string_literal: true

# Requires the `mcp` gem (MCP::Server). Replace APP_NAME and register your
# tools in build_tools (see templates/examples/ and the tool-authoring section
# of SKILL.md).
class Mcp::Server < MCP::Server
  def initialize
    super(
      name: 'APP_NAME',
      version: '0.0.1',
      tools: build_tools
    )
  end

  private

  def build_tools
    [
      # Entity (single-record) tools:
      # Mcp::Tools::GetUserTool,
      #
      # List (collection) tools:
      # Mcp::Tools::ListUsersTool,
      #
      # Analytics (aggregate-hash) tools:
      # Mcp::Tools::GetTechDebtAnalyticsTool,
    ]
  end
end
