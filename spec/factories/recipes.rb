FactoryBot.define do
  factory :recipe do
    title { "Golden Sweet Cornbread" }
    cook_time_minutes { 25 }
    prep_time_minutes { 10 }
    ratings { 4.74 }
    author { "bluegirl" }
    image_url { "https://example.com/cornbread.jpg" }
    instructions { "Mix ingredients and bake until golden." }
    ingredients_count { 8 }
    
    association :category, factory: :category
    association :cuisine, factory: :cuisine

    trait :pasta_recipe do
      title { "Pasta with Tomatoes" }
      cook_time_minutes { 20 }
      prep_time_minutes { 10 }
      ratings { 4.5 }
      author { "Chef Mario" }
      image_url { "https://example.com/pasta.jpg" }
      ingredients_count { 3 }
    end

    trait :pizza_recipe do
      title { "Cheese Pizza" }
      cook_time_minutes { 15 }
      prep_time_minutes { 5 }
      ratings { 4.0 }
      author { "Chef Luigi" }
      image_url { "https://example.com/pizza.jpg" }
      ingredients_count { 2 }
    end

    trait :monkey_bread do
      title { "Monkey Bread I" }
      cook_time_minutes { 35 }
      prep_time_minutes { 15 }
      ratings { 4.74 }
      author { "deleteduser" }
      image_url { "https://example.com/monkey-bread.jpg" }
      ingredients_count { 7 }
      association :category, factory: [:category, :monkey_bread]
    end

    trait :beer_bread do
      title { "Whole Wheat Beer Bread" }
      cook_time_minutes { 50 }
      prep_time_minutes { 10 }
      ratings { 4.52 }
      author { "Betty Latvala" }
      image_url { "https://example.com/beer-bread.jpg" }
      ingredients_count { 6 }
      association :category, factory: [:category, :quick_bread]
    end

    trait :high_rating do
      ratings { 4.8 }
    end

    trait :low_rating do
      ratings { 3.2 }
    end

    trait :quick_cook do
      cook_time_minutes { 10 }
      prep_time_minutes { 5 }
    end

    trait :slow_cook do
      cook_time_minutes { 120 }
      prep_time_minutes { 30 }
    end
  end
end
