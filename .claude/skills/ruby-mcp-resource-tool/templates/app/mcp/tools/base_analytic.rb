# frozen_string_literal: true

require_relative 'base_tool'

# Base for MCP tools that expose aggregate analytics (a computed hash, not a
# record list): authorize via policy, filter a base scope through a search
# class, then hand the filtered scope to an analytics service.
class Mcp::Tools::BaseAnalytic < Mcp::Tools::BaseTool
  class << self
    def call(**filter_params)
      new.call(filter_params: filter_params)
    end

    def record_class
      raise 'not implemented'
    end

    def analytics_class
      raise 'not implemented'
    end

    def search_class
      "Search::#{record_class.name.pluralize}".constantize
    end

    def policy_action
      :read_stats
    end

    def default_properties
      {}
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

  def call(filter_params:)
    return error_response('You do not have permission to view this data') unless permission_checker.can?(record_class, policy_action)

    @filter_params = filter_params
    filter_records

    success_response(analytics_class.call(records: @filtered_records).to_h)
  rescue StandardError => e
    error_response("Failed to get #{record_class.name.underscore.humanize.downcase} analytics: #{e.message}")
  end

  private

  def filter_records
    @filtered_records = search_class.call(scope: base_scope, filter_params: @filter_params.compact)
  end

  # Organization-scoped, policy-scoped starting relation. Override to narrow
  # it further (e.g. a specific category) before search filters are applied.
  def base_scope
    permission_checker.scoped_records(record_class)
  end

  def record_class
    self.class.record_class
  end

  def analytics_class
    self.class.analytics_class
  end

  def search_class
    self.class.search_class
  end

  def policy_action
    self.class.policy_action
  end
end
