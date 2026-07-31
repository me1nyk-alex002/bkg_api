# frozen_string_literal: true

# Builds the RFC 8414 Authorization Server Metadata document served at
# /.well-known/oauth-authorization-server.
class Oauth::Actions::BuildAuthorizationServerMetadata < BaseAction
  attr_reader :issuer

  def call
    {
      issuer: issuer,
      authorization_endpoint: "#{issuer}/oauth/authorize",
      token_endpoint: "#{issuer}/oauth/token",
      registration_endpoint: "#{issuer}/oauth/register",
      revocation_endpoint: "#{issuer}/oauth/revoke",
      response_types_supported: %w[code],
      grant_types_supported: %w[authorization_code refresh_token],
      code_challenge_methods_supported: %w[S256],
      token_endpoint_auth_methods_supported: %w[none client_secret_basic client_secret_post],
      scopes_supported: %w[mcp],
      authorization_response_iss_parameter_supported: true
    }
  end
end
