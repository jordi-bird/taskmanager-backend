class Task < ApplicationRecord
  belongs_to :user
  validates :title, presence: true
  validates :description, presence: true  # Afegit per validar la descripció
  validates :completion_date, presence: true

  # Sintaxi nova per a Rails 8
  enum :status, {
    pending: 'pending',
    in_progress: 'in_progress',
    completed: 'completed'
  }, default: 'pending'
end