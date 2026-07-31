# frozen_string_literal: true

# RFC 7009 token revocation. Revokes an access or refresh token and always
# reports success so callers cannot probe token existence.
class Oauth::Operations::RevokeToken < BaseOperation
  attr_reader :params

  def call
    revoke_if
    success({})
  end

  private

  def revoke_if
    token = OauthAccessToken.find_by(token_digest: digest) ||
            OauthAccessToken.find_by(refresh_token_digest: digest)
    token&.update!(revoked_at: Time.current)
  end

  def digest
    @digest ||= Oauth::TokenGenerator.digest(params[:token])
  end
end
