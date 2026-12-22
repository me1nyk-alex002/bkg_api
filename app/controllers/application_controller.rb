# frozen_string_literal: true

class ApplicationController < ActionController::API
  # skip_before_action :verify_authenticity_token, if: :devise_controller?

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # allow_browser versions: :modern
end
