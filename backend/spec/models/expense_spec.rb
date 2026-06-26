require 'rails_helper'

RSpec.describe Expense, type: :model do
  include FactoryBot::Syntax::Methods

  describe "validations" do
    context "date validations" do
      it "is valid when the date is today" do
        expense = build(:expense, date: Date.today)
        expect(expense).to be_valid
      end

      it "is valid when the date is in the past" do
        expense = build(:expense, date: Date.yesterday)
        expect(expense).to be_valid
      end

      it "is invalid when the date is in the future" do
        expense = build(:expense, date: Date.tomorrow)
        expect(expense).to_not be_valid
        expect(expense.errors[:date]).to include("cannot be in the future")
      end
    end
  end
end
