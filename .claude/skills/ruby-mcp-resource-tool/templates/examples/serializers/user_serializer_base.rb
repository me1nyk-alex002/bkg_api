# frozen_string_literal: true

# Base (web) serializer. File: app/serializers/<singular>_serializer.rb
# Blueprinter-style. List ONLY safe fields — exclude tokens, password hashes,
# external IDs, and sensitive JSON configs.
class UserSerializer < ApplicationSerializer
  fields :id, :email, :first_name, :last_name, :role, :level,
         :organization_id, :created_at, :updated_at
  # Do NOT expose: encrypted_password, api_token, github_token, invitation_token, details(jsonb), etc.
end
