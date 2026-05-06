# frozen_string_literal: true

class BaseOperation < Readymade::Operation
  include BaseOperations::Save

  def form_class
    self.class.name.gsub('Operations', 'Forms').constantize
  end
end
