# frozen_string_literal: true

class Api::V1::OrdersController < Api::V1::BaseController
  skip_before_action :verify_record, only: %i[index create]

  def index
    collection_response(
      Search::Orders.call(scope: scoped_collection, search_params: params),
      root: :orders,
      view: :full
    )
  end

  def show
    record_response(record, root: :order, view: :full)
  end

  def create
    operation_response(Orders::Operations::Create.call(user: current_user, record_params: record_params))
  end

  def cancel
    operation_response(Orders::Operations::Cancel.call(record: record, record_params: record_params))
  end

  def refund
    operation_response(Orders::Operations::Refund.call(record: record, record_params: record_params))
  end
end
