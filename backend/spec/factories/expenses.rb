FactoryBot.define do
  factory :expense do
    description { "Team Lunch" }
    amount { 150.50 }
    date { Date.today }
    association :category
  end
end
