# frozen_string_literal: true

class Oauth::TokensController < Oauth::ApiController
  def create
    operation = exchange_operation
    return render_oauth_error('unsupported_grant_type') unless operation

    if operation.success?
      render json: operation.data
    else
      render_oauth_error(operation.data[:error] || 'invalid_request')
    end
  end

  private

  def exchange_operation
    case params[:grant_type]
    when 'authorization_code'
      Oauth::Operations::ExchangeToken.call(params: token_params)
    when 'refresh_token'
      Oauth::Operations::RefreshToken.call(params: token_params)
    end
  end

  def token_params
    params.permit(:grant_type, :code, :redirect_uri, :client_id, :client_secret,
                  :code_verifier, :refresh_token, :resource, :scope).to_h.symbolize_keys
  end
end
