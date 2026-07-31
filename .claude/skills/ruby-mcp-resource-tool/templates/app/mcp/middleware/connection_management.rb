# frozen_string_literal: true

module Mcp::Middleware
  # Ensures ActiveRecord connections are properly managed for each request
  # and thread-local context is cleaned up.
  class ConnectionManagement
    def initialize(app)
      @app = app
    end

    def call(env)
      ActiveRecord::Base.connection_pool.with_connection do
        @app.call(env)
      end
    ensure
      Mcp.clear_context! if defined?(Mcp)
    end
  end
end
