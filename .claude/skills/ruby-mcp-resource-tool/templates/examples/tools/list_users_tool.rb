# frozen_string_literal: true

# List (collection) tool. File: app/mcp/tools/list_<plural>_tool.rb
# Requires a search service Search::Users with FORM_OPTIONS.
class Mcp::Tools::ListUsersTool < Mcp::Tools::BaseResource
  tool_name 'list_users'
  description 'Get a list of users in the organization with their details and filters'

  class << self
    def record_class
      User
    end
  end

  # Add associations to eager-load when filtering by them:
  # def filter_records_includes
  #   %i[organization]
  # end

  init_mcp_input_schema
end
