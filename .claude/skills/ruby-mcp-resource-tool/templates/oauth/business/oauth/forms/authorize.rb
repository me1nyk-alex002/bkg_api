# frozen_string_literal: true

class Oauth::Forms::Authorize < BaseForm
  PERMITTED_ATTRIBUTES = %i[client_id redirect_uri response_type scope state code_challenge code_challenge_method resource].freeze
  REQUIRED_ATTRIBUTES = %i[client_id redirect_uri response_type code_challenge].freeze

  attr_accessor(*PERMITTED_ATTRIBUTES)

  validates(*REQUIRED_ATTRIBUTES, presence: true)
end
