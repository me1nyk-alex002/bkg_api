# frozen_string_literal: true

# Wraps Pundit so MCP tools reuse the same policies as the web app.
# Requires `<Model>Policy` and `<Model>Policy::Scope` classes.
class Mcp::Auth::PermissionChecker
  def initialize(user:, organization:)
    @user = user
    @organization = organization
  end

  def can?(record_or_class, action)
    policy_class_name = if record_or_class.is_a?(Class)
                          "#{record_or_class.name}Policy"
                        else
                          "#{record_or_class.class.name}Policy"
                        end

    policy_class = policy_class_name.constantize
    policy = policy_class.new(@user, record_or_class)
    policy.public_send("#{action}?")
  rescue NameError
    # No policy exists, default to false for safety
    false
  end

  def scoped_records(model_class)
    policy_scope(model_class)
  rescue NameError
    # No policy scope exists, return organization-scoped records
    @organization.public_send(model_class.name.underscore.pluralize)
  end

  # Applies a model's Pundit policy scope on top of a custom relation, e.g. a
  # relation pre-filtered by category or by organization, instead of the bare model class.
  def policy_scope(scope)
    model_class = scope.is_a?(Class) ? scope : scope.klass
    policy_scope_class = "#{model_class.name}Policy::Scope".constantize
    policy_scope_class.new(@user, scope).resolve
  end
end
