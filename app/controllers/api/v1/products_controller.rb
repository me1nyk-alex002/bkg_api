# frozen_string_literal: true

class Api::V1::ProductsController < Api::V1::BaseController
  skip_before_action :verify_record, only: %i[index create]

  def index
    collection_response(
      Search::Products.call(scope: scoped_collection, search_params: params),
      root: :products,
      view: :full
    )
  end

  def show
    record_response(record, root: :product, view: :full)
  end

  def create
    operation_response(Products::Operations::Create.call(record_params: record_params))
  end

  def update
    operation_response(Products::Operations::Update.call(record_params: record_params, record: record))
  end

  def destroy
    operation_response(Products::Operations::Destroy.call(record: record))
  end
end
