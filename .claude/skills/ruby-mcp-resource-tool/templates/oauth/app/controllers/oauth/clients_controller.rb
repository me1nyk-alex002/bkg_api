# frozen_string_literal: true

class Oauth::ClientsController < Oauth::ApiController
  def create
    operation = Oauth::Operations::RegisterClient.call(record_params: registration_params)

    if operation.success?
      render json: registration_response(operation.data), status: :created
    else
      render_oauth_error('invalid_client_metadata', description: operation.humanized_errors)
    end
  end

  private

  def registration_params
    raw = params.permit(:client_name, :scope, :token_endpoint_auth_method, redirect_uris: [], grant_types: [])

    {
      name: raw[:client_name],
      redirect_uris: raw[:redirect_uris] || [],
      scopes: raw[:scope].presence || 'mcp',
      token_endpoint_auth_method: raw[:token_endpoint_auth_method].presence || 'none'
    }.compact
  end

  def registration_response(data)
    client = data[:record]

    {
      client_id: client.client_id,
      client_secret: data[:plain_secret],
      client_id_issued_at: client.created_at.to_i,
      redirect_uris: client.redirect_uris,
      token_endpoint_auth_method: client.token_endpoint_auth_method,
      grant_types: %w[authorization_code refresh_token],
      scope: client.scopes
    }.compact
  end
end
