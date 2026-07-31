# frozen_string_literal: true

# Base controller for machine-to-machine OAuth endpoints (token, registration,
# revocation, discovery). These are called by MCP clients, not browsers, so
# Devise authentication and CSRF protection do not apply.
class Oauth::ApiController < ActionController::Base
  skip_forgery_protection

  private

  def render_oauth_error(error, status: :bad_request, description: nil)
    body = { error: error }
    body[:error_description] = description if description.present?
    render json: body, status: status
  end
end
