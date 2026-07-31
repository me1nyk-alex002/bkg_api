# frozen_string_literal: true

# Analytics (aggregate-hash) tool. File: app/mcp/tools/get_<name>_analytics_tool.rb
# Mirror the equivalent controller's authorize -> search -> analytics chain.
class Mcp::Tools::GetTechDebtAnalyticsTool < Mcp::Tools::BaseAnalytic
  tool_name 'get_tech_debt_analytics'
  description 'Get tech debt analytics: estimate/spent hours, completion, and per-project breakdown'

  class << self
    def record_class
      TrackedScope
    end

    def search_class
      Search::TrackedScopes
    end

    def analytics_class
      Analytics::TechDebt
    end

    # Override if the controller's authorize action isn't :read_stats
    # def policy_action = :read_stats
  end

  private

  # Override only if the controller narrows the relation before the policy scope.
  # Use permission_checker.policy_scope(relation), NOT scoped_records(model).
  def base_scope
    permission_checker.policy_scope(record_class.tech_debt.where(project: organization.projects))
  end

  init_mcp_input_schema
end
