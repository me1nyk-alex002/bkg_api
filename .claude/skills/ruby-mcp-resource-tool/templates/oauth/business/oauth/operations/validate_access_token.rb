# frozen_string_literal: true

# Validates a bearer access token presented to the MCP resource server.
# Returns the owning User on success; :unauthorized for missing/invalid/expired
# tokens and :forbidden when the token is valid but not usable for this resource
# or lacks the required scope.
class Oauth::Operations::ValidateAccessToken < BaseOperation
  REQUIRED_SCOPE = 'mcp'

  attr_reader :token, :resource

  def call
    return unauthorized if token.blank?
    return unauthorized unless access_token && usable?
    return forbidden unless audience_matches?
    return forbidden unless scope_sufficient?

    success(user: access_token.user, access_token: access_token)
  end

  private

  def access_token
    @access_token ||= OauthAccessToken.find_by(token_digest: Oauth::TokenGenerator.digest(token))
  end

  def usable?
    access_token.revoked_at.nil? && access_token.expires_at&.future?
  end

  # RFC 8707 / MCP: the canonical URI has no trailing slash, but clients may
  # append one for a root path. Treat both forms as the same audience.
  def audience_matches?
    access_token.resource.blank? || normalized(access_token.resource) == normalized(resource)
  end

  def normalized(value)
    value.to_s.sub(%r{/\z}, '')
  end

  def scope_sufficient?
    access_token.scopes.to_s.split.include?(REQUIRED_SCOPE)
  end

  def unauthorized
    response(:unauthorized)
  end

  def forbidden
    response(:forbidden)
  end
end
