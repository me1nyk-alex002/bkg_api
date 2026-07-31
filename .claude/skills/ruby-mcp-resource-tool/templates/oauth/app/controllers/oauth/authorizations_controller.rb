# frozen_string_literal: true

# Browser-facing authorization endpoint. Inherits ApplicationController so the
# existing Devise session (email/password or Google) gates access — an
# unauthenticated user is sent through the normal sign-in flow and returned
# here to approve the consent screen. Adjust the parent/authentication call to
# match your app's auth (e.g. `authenticate_user!`).
class Oauth::AuthorizationsController < ApplicationController
  layout 'oauth'

  def new
    @oauth_client = OauthClient.find_by(client_id: params[:client_id])
    @authorization_params = authorization_params
    render :error, status: :bad_request unless @oauth_client
  end

  def create
    operation = Oauth::Operations::Authorize.call(
      user: current_user,
      params: authorization_params.to_h.symbolize_keys,
      issuer: request.base_url
    )

    if operation.success?
      redirect_to operation.data[:redirect_uri], allow_other_host: true
    else
      @error = operation.data[:error] || :invalid_request
      render :error, status: :bad_request
    end
  end

  private

  def authorization_params
    params.permit(:client_id, :redirect_uri, :response_type, :scope, :state,
                  :code_challenge, :code_challenge_method, :resource)
  end
end
