# frozen_string_literal: true

class Oauth::RevocationsController < Oauth::ApiController
  def create
    Oauth::Operations::RevokeToken.call(params: revocation_params)
    head :ok
  end

  private

  def revocation_params
    params.permit(:token, :token_type_hint).to_h.symbolize_keys
  end
end
