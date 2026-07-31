# frozen_string_literal: true

# Exchanges an authorization code for access + refresh tokens
# (grant_type=authorization_code). Verifies PKCE, single-use of the code,
# redirect URI, client authentication and the RFC 8707 resource binding.
class Oauth::Operations::ExchangeToken < BaseOperation
  attr_reader :params

  def call
    return validation_fail unless form.validate
    return error(:invalid_grant) unless grant_usable?
    return error(:invalid_client) unless client_authenticated?
    return error(:invalid_grant) unless redirect_uri_matches?
    return error(:invalid_target) unless resource_matches?
    return error(:invalid_grant) unless pkce_verified?

    redeem_grant!
    success(build_token_response)
  end

  private

  ACCESS_TOKEN_TTL = 1.hour

  def form
    @form ||= Oauth::Forms::ExchangeToken.new(params.dup)
  end

  def grant
    @grant ||= OauthGrant.find_by(code_digest: Oauth::TokenGenerator.digest(params[:code]))
  end

  def grant_usable?
    grant.present? && grant.redeemed_at.nil? && grant.expires_at&.future?
  end

  def oauth_client
    @oauth_client ||= grant&.oauth_client
  end

  def client_authenticated?
    return false unless oauth_client&.client_id == params[:client_id]
    return true if oauth_client.auth_none?

    ActiveSupport::SecurityUtils.secure_compare(oauth_client.secret.to_s, params[:client_secret].to_s)
  end

  def redirect_uri_matches?
    ActiveSupport::SecurityUtils.secure_compare(grant.redirect_uri.to_s, params[:redirect_uri].to_s)
  end

  def resource_matches?
    grant.resource.blank? || grant.resource == params[:resource]
  end

  def pkce_verified?
    computed = Base64.urlsafe_encode64(Digest::SHA256.digest(params[:code_verifier].to_s), padding: false)
    ActiveSupport::SecurityUtils.secure_compare(computed, grant.code_challenge.to_s)
  end

  def redeem_grant!
    grant.update!(redeemed_at: Time.current)
  end

  def build_token_response
    access_raw, access_digest = Oauth::TokenGenerator.generate
    refresh_raw, refresh_digest = Oauth::TokenGenerator.generate
    oauth_client.oauth_access_tokens.create!(
      user: grant.user,
      token_digest: access_digest,
      refresh_token_digest: refresh_digest,
      scopes: grant.scopes,
      resource: grant.resource,
      expires_at: ACCESS_TOKEN_TTL.from_now
    )

    {
      access_token: access_raw,
      refresh_token: refresh_raw,
      token_type: 'Bearer',
      expires_in: ACCESS_TOKEN_TTL.to_i,
      scope: grant.scopes
    }
  end

  def error(code)
    response(:error, error: code)
  end
end
