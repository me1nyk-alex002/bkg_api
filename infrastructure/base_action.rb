# frozen_string_literal: true

class BaseAction < Readymade::Action
  def form_class
    self.class.name.gsub('Actions', 'Forms').constantize
  end
end
