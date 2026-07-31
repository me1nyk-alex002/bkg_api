# frozen_string_literal: true

require_relative 'base_tool'

# Base for MCP tools that return a single record by ID.
class Mcp::Tools::BaseEntity < Mcp::Tools::BaseTool
  RECORD_ID_PROPERTIES = {
    record_id: {
      type: 'integer',
      description: 'The ID of the record to retrieve'
    }
  }.freeze
  DEFAULT_PROPERTIES = RECORD_ID_PROPERTIES

  class << self
    def default_properties
      DEFAULT_PROPERTIES
    end

    def call(record_id:, view: nil)
      new.call(record_id: record_id, view: view)
    end

    def record_class
      raise 'not implemented'
    end

    def build_input_properties
      properties = default_properties.dup

      begin
        serializer_class = "Mcp::Serializers::#{record_class.name}Serializer".constantize
        available_views = serializer_class::AVAILABLE_VIEWS
        if available_views.any?
          properties[:view] = {
            type: 'string',
            description: 'Serializer view to use for the record',
            enum: available_views
          }
        end
      rescue NameError, NoMethodError
        # Serializer or AVAILABLE_VIEWS not found, skip view property
      end

      properties
    end

    def init_mcp_input_schema
      input_schema(
        type: 'object',
        properties: build_input_properties,
        required: ['record_id']
      )
    end
  end

  def call(record_id:, view: nil)
    record = find_record(record_id)

    return error_response('Record not found or you have no permission to view it') if record.nil?

    unless permission_checker.can?(record, :show)
      return error_response('You do not have permission to view this record')
    end

    options = {}
    options[:view] = view if view.present?

    success_response(serialize_record(record, options))
  rescue StandardError => e
    error_response("Failed to get #{record_class.name.downcase}: #{e.message}")
  end
end
