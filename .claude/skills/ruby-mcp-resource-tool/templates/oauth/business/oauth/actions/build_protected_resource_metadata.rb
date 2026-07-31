# frozen_string_literal: true

# Builds the RFC 9728 Protected Resource Metadata document served by the MCP
# resource server at /.well-known/oauth-protected-resource.
class Oauth::Actions::BuildProtectedResourceMetadata < BaseAction
  attr_reader :resource, :authorization_server_url

  def call
    {
      resource: resource,
      authorization_servers: [authorization_server_url],
      scopes_supported: %w[mcp],
      bearer_methods_supported: %w[header]
    }
  end
end
