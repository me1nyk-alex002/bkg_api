namespace :mcp do
  desc 'Create systemd service file for MCP HTTP Server'
  task :setup_systemd do
    on roles(:app) do
      template_path = File.join(__dir__, '..', 'templates', 'mcp-http-server.service.erb')
      template = ERB.new(File.read(template_path)).result(binding)

      upload! StringIO.new(template), '/tmp/mcp-http-server.service'
      execute :sudo, :mv, '/tmp/mcp-http-server.service', '/etc/systemd/system/mcp-http-server.service'
      execute :sudo, :systemctl, 'daemon-reload'
      execute :sudo, :systemctl, :enable, 'mcp-http-server.service'
      info 'MCP HTTP Server systemd service created'
    end
  end

  desc 'Start MCP HTTP Server'
  task :start do
    on roles(:app) { execute :sudo, :systemctl, :start, 'mcp-http-server.service' }
  end

  desc 'Stop MCP HTTP Server'
  task :stop do
    on roles(:app) { execute :sudo, :systemctl, :stop, 'mcp-http-server.service' }
  end

  desc 'Restart MCP HTTP Server'
  task :restart do
    on roles(:app) { execute :sudo, :systemctl, :restart, 'mcp-http-server.service' }
  end

  desc 'Check MCP HTTP Server status'
  task :status do
    on roles(:app) { execute :sudo, :systemctl, :status, 'mcp-http-server.service' }
  end
end

# In config/deploy.rb, restart MCP automatically after each deploy:
#   namespace :deploy do
#     task :restart_mcp do
#       on roles(:app) { execute :sudo, :systemctl, :restart, 'mcp-http-server.service' }
#     end
#     after :finishing, :restart_mcp
#   end
# NOTE: restart_mcp only restarts the running process. After changing the
# systemd Environment= values, run `cap production mcp:setup_systemd` to
# re-render the unit file, then `cap production mcp:restart`.
