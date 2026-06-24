require 'rails_helper'

RSpec.describe "Api::Categories", type: :request do
  describe "GET /api/categories" do
    let!(:food) { Category.create!(name: "Food") }
    let!(:transport) { Category.create!(name: "Transport") }
    let!(:supplies) { Category.create!(name: "Supplies") }

    it "returns all categories" do
      get "/api/categories"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(3)
      expect(json.map { |c| c["name"] }).to include("Food", "Transport", "Supplies")
    end

    it "returns categories in alphabetical order" do
      get "/api/categories"

      json = JSON.parse(response.body)
      expect(json.map { |c| c["name"] }).to eq([ "Food", "Supplies", "Transport" ])
    end
  end

  describe "POST /api/categories" do
    context "with valid parameters" do
      let(:valid_attributes) { { category: { name: "Utilities" } } }

      it "creates a new Category" do
        expect {
          post api_categories_path, params: valid_attributes
        }.to change(Category, :count).by(1)
      end

      it "renders a JSON response with the new category" do
        post api_categories_path, params: valid_attributes
        expect(response).to have_http_status(:created)
        expect(response.content_type).to match(a_string_including("application/json"))

        json_response = JSON.parse(response.body)
        expect(json_response["name"]).to eq("Utilities")
      end
    end

    context "with invalid parameters" do
      let(:invalid_attributes) { { category: { name: "" } } } # Assuming validation requires name presence

      it "does not create a new Category" do
        expect {
          post api_categories_path, params: invalid_attributes
        }.to change(Category, :count).by(0)
      end

      it "renders a JSON response with errors" do
        post api_categories_path, params: invalid_attributes
        expect(response).to have_http_status(:unprocessable_entity)

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key("errors")
      end
    end
  end
end
