# frozen_string_literal: true

module Mcp::Errors
  class BaseError < StandardError; end
  class AuthenticationError < BaseError; end
  class AuthorizationError < BaseError; end
  class ValidationError < BaseError; end
  class ResourceNotFoundError < BaseError; end
end
