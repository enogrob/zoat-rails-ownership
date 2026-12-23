require "digest"
require "securerandom"

class User < ApplicationRecord
  has_many :projects, dependent: :destroy

  def issue_token!
    token = SecureRandom.hex(32)
    update!(token_digest: Digest::SHA256.hexdigest(token))
    token
  end

  def self.authenticate_token(token)
    return unless token&.match?(/\A[0-9a-f]{64}\z/)

    find_by(token_digest: Digest::SHA256.hexdigest(token))
  end
end
