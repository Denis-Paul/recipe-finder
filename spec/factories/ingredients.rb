FactoryBot.define do
  factory :ingredient do
    name { "tomato" }

    trait :cheese do
      name { "cheese" }
    end

    trait :pasta do
      name { "pasta" }
    end

    trait :flour do
      name { "flour" }
    end

    trait :sugar do
      name { "sugar" }
    end

    trait :salt do
      name { "salt" }
    end

    trait :milk do
      name { "milk" }
    end

    trait :egg do
      name { "egg" }
    end

    trait :butter do
      name { "butter" }
    end

    trait :onion do
      name { "onion" }
    end

    trait :garlic do
      name { "garlic" }
    end
  end
end
