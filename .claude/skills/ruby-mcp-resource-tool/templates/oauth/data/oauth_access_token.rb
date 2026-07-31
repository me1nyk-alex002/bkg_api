# frozen_string_literal: true

class OauthAccessToken < ApplicationRecord
  belongs_to :oauth_client
  belongs_to :user

  validates :token_digest, presence: true, uniqueness: true
  validates :refresh_token_digest, uniqueness: true, allow_nil: true
  validates :expires_at, presence: true
end
