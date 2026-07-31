# frozen_string_literal: true

# MCP serializer. File: app/mcp/serializers/<singular>_serializer.rb
# Inherits the web serializer; add MCP-specific views if needed.
class Mcp::Serializers::UserSerializer < UserSerializer
  AVAILABLE_VIEWS = %i[for_index for_full].freeze

  view :mcp_for_index do
  end

  view :mcp_for_full do
  end
end
