# frozen_string_literal: true

class Oauth::Forms::ExchangeToken < BaseForm
  PERMITTED_ATTRIBUTES = %i[grant_type code redirect_uri client_id client_secret code_verifier resource].freeze
  REQUIRED_ATTRIBUTES = %i[code redirect_uri client_id code_verifier].freeze

  attr_accessor(*PERMITTED_ATTRIBUTES)

  validates(*REQUIRED_ATTRIBUTES, presence: true)
end
