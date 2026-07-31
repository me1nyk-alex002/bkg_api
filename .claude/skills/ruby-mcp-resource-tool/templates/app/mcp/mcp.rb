# frozen_string_literal: true

# MCP namespace and configuration.
# This file loads first alphabetically to ensure modules exist before other
# files use inline namespace style (e.g. Mcp::Tools::BaseResource).

module Mcp
  module Auth; end
  module Errors; end
  module Middleware; end
  module Resources; end
  module Serializers; end
  module Tools; end
  module Transports; end

  class Configuration
    attr_accessor :enabled, :transport, :http_port, :http_host, :allowed_origins,
                  :session_timeout, :log_level, :rate_limit_enabled,
                  :canonical_uri, :authorization_server_url, :allow_legacy_token

    def initialize
      @enabled = ENV.fetch('MCP_ENABLED', 'true') == 'true'
      @transport = ENV.fetch('MCP_TRANSPORT', 'http') # 'stdio' or 'http'
      @http_port = ENV.fetch('MCP_HTTP_PORT', '9393').to_i
      @http_host = ENV.fetch('MCP_HTTP_HOST', 'localhost')
      @allowed_origins = ENV.fetch('MCP_ALLOWED_ORIGINS', '*').split(',')
      @session_timeout = ENV.fetch('MCP_SESSION_TIMEOUT', '3600').to_i
      @log_level = ENV.fetch('MCP_LOG_LEVEL', 'info').to_sym
      @rate_limit_enabled = ENV.fetch('MCP_RATE_LIMIT_ENABLED', 'true') == 'true'
      # OAuth 2.1: this server's RFC 8707 resource identifier (token audience)
      @canonical_uri = ENV.fetch('MCP_CANONICAL_URI', "http://#{@http_host}:#{@http_port}")
      # Origin of the authorization server advertised in Protected Resource Metadata
      @authorization_server_url = ENV.fetch('MCP_AUTHORIZATION_SERVER_URL', 'http://localhost:3000')
      # Keep accepting legacy static api_token during the OAuth migration window
      @allow_legacy_token = ENV.fetch('MCP_ALLOW_LEGACY_TOKEN', 'true') == 'true'
    end

    def protected_resource_metadata_url
      "#{canonical_uri}/.well-known/oauth-protected-resource"
    end
  end

  class << self
    attr_accessor :configuration

    # Thread-safe context storage. Assumes an ActiveSupport::CurrentAttributes
    # class `Current` with `user` and `organization` attributes.
    def current_organization
      Current.organization || Thread.current[:mcp_organization]
    end

    def current_organization=(org)
      Current.organization = Thread.current[:mcp_organization] = org
    end

    def current_user
      Current.user || Thread.current[:mcp_user]
    end

    def current_user=(user)
      Current.user = Thread.current[:mcp_user] = user
    end

    def configure
      self.configuration ||= Configuration.new
      yield(configuration) if block_given?
      configuration
    end

    def reset_configuration!
      self.configuration = Configuration.new
    end

    # Clear thread context to prevent leaks (called by ConnectionManagement)
    def clear_context!
      Thread.current[:mcp_organization] = nil
      Thread.current[:mcp_user] = nil
    end
  end
end
