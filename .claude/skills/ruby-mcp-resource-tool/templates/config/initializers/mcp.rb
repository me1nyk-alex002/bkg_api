# frozen_string_literal: true

# MCP (Model Context Protocol) Server Configuration
# Ignore app/mcp from Zeitwerk autoloading - it's manually required here.
# This prevents Zeitwerk from expecting files to define constants matching their path.
Rails.autoloaders.main.ignore(Rails.root.join('app/mcp'))

# Defer MCP loading to after_initialize to ensure data models and business classes are loaded
Rails.application.config.after_initialize do
  # Load MCP base module first to define Mcp namespace and submodules
  require Rails.root.join('app/mcp/mcp.rb')

  # Manually load remaining MCP files in sorted order (base classes before subclasses)
  Dir.glob(Rails.root.join('app/mcp/**/*.rb')).sort.each do |file|
    require file unless File.basename(file) == 'mcp.rb'
  end
end
