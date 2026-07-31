# frozen_string_literal: true
#
# Add these routes to config/routes.rb (inside Rails.application.routes.draw).

# OAuth 2.1 authorization server for the MCP resource server (hand-rolled)
namespace :oauth do
  get 'authorize', to: 'authorizations#new', as: :authorize
  post 'authorize', to: 'authorizations#create', as: :authorize_submit
  post 'token', to: 'tokens#create'
  post 'register', to: 'clients#create'
  post 'revoke', to: 'revocations#create'
end

get '/.well-known/oauth-authorization-server',
    to: 'well_known/authorization_server_metadata#show'
