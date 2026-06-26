class Expense < ApplicationRecord
  belongs_to :category

  # Pre-existing validations (keep whatever you already have here, e.g., description, amount)
  validates :description, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }

  # Add the custom date validation rules
  validates :date, presence: true
  validate :date_cannot_be_in_the_future

  private

  def date_cannot_be_in_the_future
    if date.present? && date > Date.today
      errors.add(:date, "cannot be in the future")
    end
  end
end
