# frozen_string_literal: true

module Mcp::Transports
  class StandardHttpTransport
    attr_reader :server

    def initialize(server)
      @server = server
    end

    # Handle incoming HTTP request.
    # auth_status is one of :ok, :forbidden, :unauthorized (set by the Rack app).
    # Returns [status, headers, body].
    def handle_request(request, auth_status = :ok)
      path = request.path_info
      method = request.request_method

      Rails.logger.info "[MCP Standard HTTP] #{method} #{path}"

      return protected_resource_metadata if protected_resource_metadata_request?(method, path)

      case [method, path]
      when ['POST', '/'], ['POST', ''], ['POST', '/mcp'], ['POST', '/mcp/']
        return unauthorized_response if auth_status == :unauthorized
        return forbidden_response if auth_status == :forbidden

        handle_message(request)
      else
        Rails.logger.warn "[MCP Standard HTTP] Unknown endpoint: #{method} #{path}"
        [404, { 'Content-Type' => 'application/json' }, [json_error(-32601, "Endpoint not found: #{method} #{path}")]]
      end
    rescue StandardError => e
      Rails.logger.error "[MCP Standard HTTP] Error handling request: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
      [500, { 'Content-Type' => 'application/json' }, [json_error(-32603, 'Internal error', e.message)]]
    end

    private

    # RFC 9728 Protected Resource Metadata. Served without authentication and
    # tolerant of the proxied path prefix (e.g. /mcp/.well-known/...).
    def protected_resource_metadata_request?(method, path)
      method == 'GET' && path.end_with?('/.well-known/oauth-protected-resource')
    end

    def protected_resource_metadata
      body = Oauth::Actions::BuildProtectedResourceMetadata.call(
        resource: Mcp.configuration.canonical_uri,
        authorization_server_url: Mcp.configuration.authorization_server_url
      )
      [200, { 'Content-Type' => 'application/json' }, [body.to_json]]
    end

    def unauthorized_response
      [401, auth_challenge_headers, [json_error(-32001, 'Unauthorized')]]
    end

    def forbidden_response
      [403, auth_challenge_headers('insufficient_scope'), [json_error(-32002, 'Forbidden')]]
    end

    def auth_challenge_headers(error = nil)
      challenge = %(Bearer resource_metadata="#{Mcp.configuration.protected_resource_metadata_url}", scope="mcp")
      challenge = %(Bearer error="#{error}", #{challenge.sub('Bearer ', '')}) if error
      { 'Content-Type' => 'application/json', 'WWW-Authenticate' => challenge }
    end

    # Handle JSON-RPC message and return response immediately
    def handle_message(request)
      body = request.body.read
      json_rpc_request = JSON.parse(body)

      Rails.logger.info "[MCP Standard HTTP] Received: #{json_rpc_request['method']} (id: #{json_rpc_request['id']})"

      response_json = @server.handle_json(body)

      if response_json.present? && response_json != 'null'
        [200, { 'Content-Type' => 'application/json' }, [response_json]]
      else
        [204, {}, ['']]
      end
    rescue JSON::ParserError
      [400, { 'Content-Type' => 'application/json' }, [json_error(-32700, 'Parse error')]]
    rescue StandardError => e
      Rails.logger.error "[MCP Standard HTTP] Error handling message: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
      [500, { 'Content-Type' => 'application/json' }, [json_error(-32603, 'Internal error', e.message)]]
    end

    # Generate JSON-RPC error response
    def json_error(code, message, data = nil)
      error = { jsonrpc: '2.0', error: { code: code, message: message } }
      error[:error][:data] = data if data
      error.to_json
    end
  end
end
