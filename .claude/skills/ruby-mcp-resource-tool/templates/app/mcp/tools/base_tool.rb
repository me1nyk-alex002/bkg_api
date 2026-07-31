# frozen_string_literal: true

# Requires the `mcp` gem (MCP::Tool) and a Blueprinter-style serializer that
# responds to `render_as_hash`. Serializers live in Mcp::Serializers::*.
class Mcp::Tools::BaseTool < MCP::Tool
  def organization
    Mcp.current_organization
  end

  def current_user
    Mcp.current_user
  end

  def permission_checker
    @permission_checker ||= Mcp::Auth::PermissionChecker.new(
      user: current_user,
      organization: organization
    )
  end

  def success_response(data)
    MCP::Tool::Response.new([{
      type: 'text',
      text: JSON.pretty_generate(data)
    }])
  end

  def error_response(message, details = nil)
    error_data = { error: message }
    error_data[:details] = details if details

    MCP::Tool::Response.new([{
      type: 'text',
      text: JSON.pretty_generate(error_data)
    }], error: true)
  end

  def serialize_collection(collection, options = {})
    serializer_class = options.delete(:serializer) || serializer_class(collection.klass.name)
    serializer_class.render_as_hash(collection, options)
  end

  def serialize_record(record, options = {})
    serializer_class = options.delete(:serializer) || serializer_class(record.class.name)
    view = resolve_view(serializer_class, options.delete(:view), :for_index) if serializer_class.const_defined?(:AVAILABLE_VIEWS)
    options[:view] = view if view.present?
    serializer_class.render_as_hash(record, { root: :data }.merge(options))
  end

  private

  def find_record(record_id)
    permission_checker.scoped_records(record_class).find_by(id: record_id)
  end

  def record_class
    self.class.record_class
  end

  def serializer_class(model_name = nil)
    "Mcp::Serializers::#{model_name}Serializer".constantize
  end

  def resolve_view(serializer_class, view, default_view)
    :"mcp_#{serializer_class::AVAILABLE_VIEWS.include?(view&.to_sym) ? view.to_sym : default_view}"
  end

  def setup_instance_variables(**args)
    args.each do |name, value|
      instance_variable_set("@#{name}", value)
    end
  end
end
