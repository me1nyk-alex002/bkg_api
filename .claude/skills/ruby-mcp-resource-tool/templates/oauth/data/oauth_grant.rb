# frozen_string_literal: true

class OauthGrant < ApplicationRecord
  enum code_challenge_method: { s256: 0 }, _prefix: :challenge

  belongs_to :oauth_client
  belongs_to :user

  validates :code_digest, presence: true, uniqueness: true
  validates :code_challenge, :redirect_uri, :expires_at, presence: true
end
