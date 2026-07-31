# frozen_string_literal: true

require_relative 'base_tool'

# Base for MCP tools that return a paginated, filtered collection.
# Requires a search service Search::<PluralModel> exposing FORM_OPTIONS and .call(scope:, filter_params:).
class Mcp::Tools::BaseResource < Mcp::Tools::BaseTool
  PAGINATION_PROPERTIES = {
    limit: {
      type: 'integer',
      description: 'Maximum number of records to return'
    },
    offset: {
      type: 'integer',
      description: 'Number of records to skip for pagination'
    }
  }.freeze
  DEFAULT_PROPERTIES = PAGINATION_PROPERTIES
  DEFAULT_LIMIT = 25

  class << self
    def default_properties
      DEFAULT_PROPERTIES
    end

    def default_limit
      DEFAULT_LIMIT
    end

    def call(limit: default_limit, offset: 0, **filter_params)
      new.call(limit: limit, offset: offset, filter_params: filter_params)
    end

    def record_class
      raise 'not implemented'
    end

    def search_class
      "Search::#{record_class.name.pluralize}".constantize
    end

    def build_input_properties
      properties = default_properties.dup

      search_class::FORM_OPTIONS.each do |key, value|
        property = { description: "Filter by #{key.to_s.humanize.downcase}" }

        case value
        when Array
          property[:type] = 'string'
          property[:enum] = value if value.all? { |v| v.is_a?(String) }
        when Integer, Numeric
          property[:type] = 'number'
        when String
          property[:type] = 'string'
        else
          property[:type] = 'string'
        end

        properties[key] = property
      end

      properties
    end

    def init_mcp_input_schema
      input_schema(
        type: 'object',
        properties: build_input_properties
      )
    end
  end

  def call(limit:, offset:, filter_params:)
    list_records_call(limit:, offset:, filter_params:)
  end

  def list_records_call(limit:, offset:, filter_params:)
    setup_instance_variables(limit: limit, offset: offset, filter_params: filter_params)

    filter_records
    apply_pagination

    filtered_records_response
  end

  def filter_records
    @filtered_records = search_class.call(
      scope: filter_records_includes.present? ? permission_checker.scoped_records(record_class).includes(*filter_records_includes) : permission_checker.scoped_records(record_class),
      filter_params: @filter_params.compact
    )

    @filtered_records_count = @filtered_records.count.dup

    @filtered_records
  end

  def apply_pagination
    @paginated_records = @filtered_records.limit(@limit).offset(@offset)
  end

  # Associations to include in the scope query so filtering by associated records works.
  def filter_records_includes
    []
  end

  def filtered_records_response
    success_response(
      total: @filtered_records_count,
      limit: @limit,
      offset: @offset,
      filters_applied: @filter_params.except(:server_context),
      records: serialize_collection(@paginated_records)
    )
  end

  def default_properties
    DEFAULT_PROPERTIES
  end

  def record_class
    self.class.record_class
  end

  def search_class
    self.class.search_class
  end
end
