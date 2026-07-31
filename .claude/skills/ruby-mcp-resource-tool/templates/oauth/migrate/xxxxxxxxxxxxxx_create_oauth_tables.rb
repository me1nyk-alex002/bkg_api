# frozen_string_literal: true

# Rename with a real timestamp prefix, e.g. 20260715000000_create_oauth_tables.rb
class CreateOauthTables < ActiveRecord::Migration[7.1]
  def change
    create_table :oauth_clients do |t|
      t.string :client_id, null: false
      t.string :secret
      t.string :name
      t.jsonb :redirect_uris, null: false, default: []
      t.string :scopes, null: false, default: 'mcp'
      t.integer :token_endpoint_auth_method, null: false, default: 0
      t.timestamps
    end
    add_index :oauth_clients, :client_id, unique: true

    create_table :oauth_grants do |t|
      t.references :oauth_client, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :code_digest, null: false
      t.string :code_challenge, null: false
      t.integer :code_challenge_method, null: false, default: 0
      t.string :redirect_uri, null: false
      t.string :scopes, null: false, default: 'mcp'
      t.string :resource
      t.datetime :expires_at, null: false
      t.datetime :redeemed_at
      t.timestamps
    end
    add_index :oauth_grants, :code_digest, unique: true

    create_table :oauth_access_tokens do |t|
      t.references :oauth_client, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :token_digest, null: false
      t.string :refresh_token_digest
      t.string :scopes, null: false, default: 'mcp'
      t.string :resource
      t.datetime :expires_at, null: false
      t.datetime :revoked_at
      t.timestamps
    end
    add_index :oauth_access_tokens, :token_digest, unique: true
    add_index :oauth_access_tokens, :refresh_token_digest, unique: true
  end
end
