FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }

    trait :dessert do
      name { "Dessert" }
    end

    trait :appetizer do
      name { "Appetizer" }
    end

    trait :cornbread do
      name { "Cornbread" }
    end

    trait :monkey_bread do
      name { "Monkey Bread" }
    end

    trait :quick_bread do
      name { "Quick Bread" }
    end
  end
end
