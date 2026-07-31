# frozen_string_literal: true

class Oauth::Forms::RegisterClient < BaseForm
  PERMITTED_ATTRIBUTES = %i[name redirect_uris scopes token_endpoint_auth_method].freeze
  REQUIRED_ATTRIBUTES = %i[redirect_uris].freeze

  attr_accessor(*PERMITTED_ATTRIBUTES)

  validates(*REQUIRED_ATTRIBUTES, presence: true)
  validate :redirect_uris_secure

  private

  def redirect_uris_secure
    Array(redirect_uris).each do |uri|
      errors.add(:redirect_uris, :invalid) unless secure_redirect_uri?(uri)
    end
  end

  def secure_redirect_uri?(uri)
    parsed = URI.parse(uri.to_s)
    parsed.scheme == 'https' || loopback?(parsed)
  rescue URI::InvalidURIError
    false
  end

  def loopback?(parsed)
    parsed.scheme == 'http' && %w[localhost 127.0.0.1 ::1].include?(parsed.host)
  end
end
