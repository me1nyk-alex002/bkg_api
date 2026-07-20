# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  include Readymade::Model::Filterable
  include ActionScope

  self.abstract_class = true
end
