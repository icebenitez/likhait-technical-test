require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
  let!(:older_expense) do
    Expense.create!(
      description: "Yesterday's Taxi",
      amount: 50.00,
      category: transport_category,
      date: Date.yesterday,
      created_at: 2.hours.ago
    )
  end

  let!(:newer_expense) do
    Expense.create!(
      description: "Today's Lunch",
      amount: 100.00,
      category: food_category,
      date: Date.today,
      created_at: 1.hour.ago
    )
  end

  let!(:expense_tie_1) do
    Expense.create!(
      description: "Tie 1 (Earlier Creation)",
      amount: 20.00,
      category: food_category,
      date: Date.today,
      created_at: 30.minutes.ago
    )
  end

  let!(:expense_tie_2) do
    Expense.create!(
      description: "Tie 2 (Later Creation)",
      amount: 30.00,
      category: food_category,
      date: Date.today,
      created_at: 10.minutes.ago
    )
  end

    it "returns all expenses with category information" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(4)
    end

    it "returns expenses sorted primarily by date descending, then by created_at descending" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      returned_ids = json.map { |e| e["id"] }

      # Expected exact order:
      # 1. Today's items cluster at the top. Between tie_1 and tie_2, tie_2 comes first (newer created_at).
      # 2. Today's single item (newer_expense) comes next.
      # 3. Yesterday's item (older_expense) goes to the bottom.
      expected_order = [ expense_tie_2.id, expense_tie_1.id, newer_expense.id, older_expense.id ]

      expect(returned_ids).to eq(expected_order)
    end
  end

  describe "POST /api/expenses" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          expense: {
            description: "Team Lunch",
            amount: 150.50,
            category_id: food_category.id,
            date: Date.today
          }
        }
      end

      it "creates a new expense" do
        expect {
          post "/api/expenses", params: valid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["description"]).to eq("Team Lunch")
        expect(json["amount"]).to eq("150.5")
      end
    end

    context "with invalid parameters" do
      it "with negative amounts" do
        invalid_params = {
          expense: {
            description: "Invalid expense",
            amount: -100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "with empty descriptions" do
        invalid_params = {
          expense: {
            description: "",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end
  end
end
