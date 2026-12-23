class Task < ApplicationRecord
  STATUSES = %w[todo doing done].freeze

  belongs_to :project
  validates :status, inclusion: { in: STATUSES }
end
