# frozen_string_literal: true

class Oauth::Forms::RefreshToken < BaseForm
  PERMITTED_ATTRIBUTES = %i[grant_type refresh_token client_id client_secret resource scope].freeze
  REQUIRED_ATTRIBUTES = %i[refresh_token client_id].freeze

  attr_accessor(*PERMITTED_ATTRIBUTES)

  validates(*REQUIRED_ATTRIBUTES, presence: true)
end
