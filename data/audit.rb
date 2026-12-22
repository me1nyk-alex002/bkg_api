# frozen_string_literal: true

class Audit < Audited::Audit
  self.table_name = 'audits'
end
