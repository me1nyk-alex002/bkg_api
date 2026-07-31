# frozen_string_literal: true

# Generates high-entropy OAuth tokens and their storage digests.
# Raw tokens are returned to the client once and never persisted; only the
# SHA-256 digest is stored, so a database leak does not expose usable tokens.
class Oauth::TokenGenerator
  RAW_BYTES = 48

  def self.generate
    raw = SecureRandom.urlsafe_base64(RAW_BYTES)
    [raw, digest(raw)]
  end

  def self.digest(raw)
    Digest::SHA256.hexdigest(raw.to_s)
  end
end
