# frozen_string_literal: true

class WellKnown::AuthorizationServerMetadataController < Oauth::ApiController
  def show
    render json: Oauth::Actions::BuildAuthorizationServerMetadata.call(issuer: request.base_url)
  end
end
