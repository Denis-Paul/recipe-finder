FactoryBot.define do
  factory :recipe_ingredient do
    description { "diced tomatoes" }
    
    association :recipe, factory: :recipe
    association :ingredient, factory: :ingredient

    trait :cheese_ingredient do
      description { "mozzarella cheese" }
      association :ingredient, factory: [:ingredient, :cheese]
    end

    trait :pasta_ingredient do
      description { "cooked pasta" }
      association :ingredient, factory: [:ingredient, :pasta]
    end

    trait :flour_ingredient do
      description { "all-purpose flour" }
      association :ingredient, factory: [:ingredient, :flour]
    end

    trait :sugar_ingredient do
      description { "white sugar" }
      association :ingredient, factory: [:ingredient, :sugar]
    end

    trait :minimal_description do
      description { "ingredient" }
    end
  end
end
