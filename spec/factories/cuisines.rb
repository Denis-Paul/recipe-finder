FactoryBot.define do
  factory :cuisine do
    sequence(:name) { |n| "Cuisine #{n}" }

    trait :american do
      name { "American" }
    end

    trait :mexican do
      name { "Mexican" }
    end

    trait :french do
      name { "French" }
    end

    trait :asian do
      name { "Asian" }
    end

    trait :mediterranean do
      name { "Mediterranean" }
    end
  end
end
