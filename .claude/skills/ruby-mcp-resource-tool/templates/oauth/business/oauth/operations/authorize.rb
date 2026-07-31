# frozen_string_literal: true

# Handles the OAuth 2.1 authorization-code grant consent step. Runs after the
# user has authenticated in the browser and approved the consent form. Issues a
# single-use authorization code bound to the client, redirect URI, PKCE
# challenge and target resource.
class Oauth::Operations::Authorize < BaseOperation
  attr_reader :user, :params, :issuer

  def call
    return validation_fail unless form.validate
    return error(:invalid_request) unless response_type_code?
    return error(:invalid_client) unless oauth_client
    return error(:invalid_request) unless redirect_uri_registered?
    return error(:invalid_request) unless pkce_supported?

    create_grant!
    success(redirect_uri: build_callback_url, code: @plain_code, state: params[:state])
  end

  private

  def form
    @form ||= Oauth::Forms::Authorize.new(params.dup)
  end

  def oauth_client
    @oauth_client ||= OauthClient.find_by(client_id: params[:client_id])
  end

  def response_type_code?
    params[:response_type].to_s == 'code'
  end

  def redirect_uri_registered?
    Array(oauth_client.redirect_uris).include?(params[:redirect_uri])
  end

  def pkce_supported?
    params[:code_challenge].present? && params[:code_challenge_method].to_s.upcase == 'S256'
  end

  def create_grant!
    @plain_code, code_digest = Oauth::TokenGenerator.generate
    oauth_client.oauth_grants.create!(
      user: user,
      code_digest: code_digest,
      code_challenge: params[:code_challenge],
      code_challenge_method: :s256,
      redirect_uri: params[:redirect_uri],
      scopes: requested_scopes,
      resource: params[:resource],
      expires_at: 1.minute.from_now
    )
  end

  def requested_scopes
    params[:scope].presence || 'mcp'
  end

  def build_callback_url
    uri = URI.parse(params[:redirect_uri])
    query = URI.decode_www_form(uri.query || '')
    query << ['code', @plain_code]
    query << ['state', params[:state]] if params[:state].present?
    query << ['iss', issuer] if issuer.present?
    uri.query = URI.encode_www_form(query)
    uri.to_s
  end

  def error(code)
    response(:error, error: code)
  end
end
