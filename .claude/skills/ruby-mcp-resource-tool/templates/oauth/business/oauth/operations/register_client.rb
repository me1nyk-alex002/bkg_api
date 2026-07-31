# frozen_string_literal: true

# RFC 7591 Dynamic Client Registration. Creates an OauthClient from the
# metadata an MCP client submits and returns its credentials once.
class Oauth::Operations::RegisterClient < BaseOperation
  def call
    build_record
    mutate_record_call! do
      success(record: record, plain_secret: @plain_secret)
    end
  end

  private

  def build_record
    @record = OauthClient.new(client_id: generate_client_id)
  end

  def form_class
    Oauth::Forms::RegisterClient
  end

  def assign_attributes
    super
    assign_secret_if
  end

  def assign_secret_if
    return if record.auth_none?

    @plain_secret = SecureRandom.hex(32)
    record.secret = @plain_secret
  end

  def generate_client_id
    "mcp-#{SecureRandom.hex(16)}"
  end
end
