# frozen_string_literal: true

module Users
  module TemporaryData
    extend ActiveSupport::Concern

    def accept_invitation_url
      Rails.cache.read("users/#{email}/accept_invitation_url")
    end

    def accept_invitation_url=(value)
      Rails.cache.write("users/#{email}/accept_invitation_url", value, expires_in: default_ex)
    end

    def accept_password_url
      Rails.cache.read("users/#{email}/accept_password_url")
    end

    def accept_password_url=(value)
      Rails.cache.write("users/#{email}/accept_password_url", value, expires_in: default_ex)
    end

    def accept_confirm_url
      Rails.cache.read("users/#{email}/accept_confirm_url")
    end

    def accept_confirm_url=(value)
      Rails.cache.write("users/#{email}/accept_confirm_url", value, expires_in: default_ex)
    end

    private

    def default_ex
      24.hours.from_now.to_i
    end
  end
end
