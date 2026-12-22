# frozen_string_literal: true

class FinancialTransactions::Operations::UpdateStatus < BaseOperation
  ALLOWED_TRANSITIONS = {
    'pending' => %w[completed failed expired],
    'failed' => %w[completed expired],
    'completed' => [],
    'expired' => []
  }.freeze

  def call
    return validation_fail unless form_valid?
    return response(:skipped, consider_success: true) unless transition_allowed?

    mutate_record_call!
  end

  private

  def transition_allowed?
    ALLOWED_TRANSITIONS.fetch(record.status, []).include?(record_params[:status].to_s)
  end
end
