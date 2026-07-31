# frozen_string_literal: true

# Rotates a refresh token (grant_type=refresh_token): revokes the presented
# token and issues a fresh access + refresh pair bound to the same user,
# scopes and resource audience.
class Oauth::Operations::RefreshToken < BaseOperation
  attr_reader :params

  def call
    return validation_fail unless form.validate
    return error(:invalid_grant) unless existing_token_usable?
    return error(:invalid_client) unless client_authenticated?

    rotate!
    success(build_token_response)
  end

  private

  ACCESS_TOKEN_TTL = 1.hour

  def form
    @form ||= Oauth::Forms::RefreshToken.new(params.dup)
  end

  def existing_token
    @existing_token ||= OauthAccessToken.find_by(refresh_token_digest: Oauth::TokenGenerator.digest(params[:refresh_token]))
  end

  def existing_token_usable?
    existing_token.present? && existing_token.revoked_at.nil?
  end

  def oauth_client
    @oauth_client ||= existing_token&.oauth_client
  end

  def client_authenticated?
    return false unless oauth_client&.client_id == params[:client_id]
    return true if oauth_client.auth_none?

    ActiveSupport::SecurityUtils.secure_compare(oauth_client.secret.to_s, params[:client_secret].to_s)
  end

  def rotate!
    existing_token.update!(revoked_at: Time.current)
    access_raw, access_digest = Oauth::TokenGenerator.generate
    refresh_raw, refresh_digest = Oauth::TokenGenerator.generate
    @issued = { access_raw: access_raw, refresh_raw: refresh_raw }
    oauth_client.oauth_access_tokens.create!(
      user: existing_token.user,
      token_digest: access_digest,
      refresh_token_digest: refresh_digest,
      scopes: existing_token.scopes,
      resource: existing_token.resource,
      expires_at: ACCESS_TOKEN_TTL.from_now
    )
  end

  def build_token_response
    {
      access_token: @issued[:access_raw],
      refresh_token: @issued[:refresh_raw],
      token_type: 'Bearer',
      expires_in: ACCESS_TOKEN_TTL.to_i,
      scope: existing_token.scopes
    }
  end

  def error(code)
    response(:error, error: code)
  end
end
