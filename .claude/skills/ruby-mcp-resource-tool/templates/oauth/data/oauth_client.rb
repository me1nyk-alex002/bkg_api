# frozen_string_literal: true

# Data layer (data/oauth_client.rb). If your app keeps models in app/models,
# put it there and drop the ABDI-specific includes.
class OauthClient < ApplicationRecord
  encrypts :secret

  enum token_endpoint_auth_method: { none: 0, client_secret_basic: 10, client_secret_post: 20 }, _prefix: :auth

  has_many :oauth_grants, dependent: :destroy
  has_many :oauth_access_tokens, dependent: :destroy

  validates :client_id, presence: true, uniqueness: true
  validates :redirect_uris, presence: true
end
