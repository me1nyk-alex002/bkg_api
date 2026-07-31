# frozen_string_literal: true

# Entity (single-record) tool. File: app/mcp/tools/get_<singular>_tool.rb
class Mcp::Tools::GetUserTool < Mcp::Tools::BaseEntity
  tool_name 'get_user'
  description 'Get detailed information about a specific user by ID'

  class << self
    def record_class
      User
    end
  end

  init_mcp_input_schema
end
