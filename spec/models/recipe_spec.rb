require 'rails_helper'

RSpec.describe Recipe, type: :model do
  let(:category) { Category.create!(name: "Main Course") }
  let(:cuisine) { Cuisine.create!(name: "Italian") }
  
  describe "associations" do
    it 'belongs to category' do
      recipe = create(:recipe, category: category, cuisine: cuisine)
      expect(recipe.category).to be_present
      expect(recipe.category).to be_a(Category)
    end

    it 'belongs to cuisine (optional)' do
      recipe = create(:recipe, category: category, cuisine: nil)
      expect(recipe).to be_valid
      expect(recipe.cuisine).to be_nil
    end

    it 'has many recipe_ingredients' do
      recipe = create(:recipe, category: category, cuisine: cuisine)
      ingredient = create(:ingredient)
      recipe_ingredient = create(:recipe_ingredient, recipe: recipe, ingredient: ingredient)
      
      expect(recipe.recipe_ingredients).to include(recipe_ingredient)
    end

    it 'has many ingredients through recipe_ingredients' do
      recipe = create(:recipe, category: category, cuisine: cuisine)
      ingredient = create(:ingredient)
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient)
      
      expect(recipe.ingredients).to include(ingredient)
    end
  end

  describe "validations" do
    it 'validates presence of title' do
      recipe = Recipe.new(category: category)
      expect(recipe).not_to be_valid
      expect(recipe.errors[:title]).to include("can't be blank")
    end
  end

  describe "scopes" do
    let!(:recipe1) { Recipe.create!(title: "Simple Pasta", category: category, ingredients_count: 3) }
    let!(:recipe2) { Recipe.create!(title: "Complex Dish", category: category, ingredients_count: 8) }
    let!(:recipe3) { Recipe.create!(title: "Medium Recipe", category: category, ingredients_count: 5) }

    describe ".order_by_relevance" do
      it "orders recipes by ingredients count ascending (simplest first)" do
        expect(Recipe.order_by_relevance).to eq([recipe1, recipe3, recipe2])
      end
    end

    describe ".with_rating_above" do
      before do
        recipe1.update!(ratings: 4.5)
        recipe2.update!(ratings: 3.2)
        recipe3.update!(ratings: 4.8)
      end

      it "returns recipes with rating above threshold" do
        results = Recipe.with_rating_above(4.0)
        expect(results).to include(recipe1, recipe3)
        expect(results).not_to include(recipe2)
      end
    end

    describe ".for_ingredients" do
      let!(:chicken) { Ingredient.create!(name: "chicken") }
      let!(:rice) { Ingredient.create!(name: "rice") }
      let!(:tomato) { Ingredient.create!(name: "tomato") }

      before do
        # Recipe1 has chicken and rice
        RecipeIngredient.create!(recipe: recipe1, ingredient: chicken, description: "1 lb chicken breast")
        RecipeIngredient.create!(recipe: recipe1, ingredient: rice, description: "2 cups rice")
        
        # Recipe2 has chicken and tomato
        RecipeIngredient.create!(recipe: recipe2, ingredient: chicken, description: "2 lbs chicken thighs")
        RecipeIngredient.create!(recipe: recipe2, ingredient: tomato, description: "3 tomatoes")
        
        # Recipe3 has all three
        RecipeIngredient.create!(recipe: recipe3, ingredient: chicken, description: "1 chicken")
        RecipeIngredient.create!(recipe: recipe3, ingredient: rice, description: "1 cup rice")
        RecipeIngredient.create!(recipe: recipe3, ingredient: tomato, description: "2 tomatoes")
      end

      it "returns recipes that contain ALL specified ingredients" do
        results = Recipe.for_ingredients(["chicken", "rice"])
        expect(results).to include(recipe1, recipe3)
        expect(results).not_to include(recipe2)
      end

      it "returns recipes that contain the single specified ingredient" do
        results = Recipe.for_ingredients(["chicken"])
        expect(results).to include(recipe1, recipe2, recipe3)
      end

      it "returns empty when no recipes match all ingredients" do
        results = Recipe.for_ingredients(["nonexistent"])
        expect(results).to be_empty
      end
    end
  end

  describe "#total_time_minutes" do
    it "returns sum of cook and prep time" do
      recipe = Recipe.new(cook_time_minutes: 30, prep_time_minutes: 15)
      expect(recipe.total_time_minutes).to eq(45)
    end

    it "handles nil values" do
      recipe = Recipe.new(cook_time_minutes: nil, prep_time_minutes: 15)
      expect(recipe.total_time_minutes).to eq(15)
    end

    it "returns 0 when both times are nil" do
      recipe = Recipe.new(cook_time_minutes: nil, prep_time_minutes: nil)
      expect(recipe.total_time_minutes).to eq(0)
    end
  end

  describe "#update_ingredients_count!" do
    let(:recipe) { Recipe.create!(title: "Test Recipe", category: category) }
    let(:ingredient1) { Ingredient.create!(name: "salt") }
    let(:ingredient2) { Ingredient.create!(name: "pepper") }

    it "updates the ingredients count based on associated ingredients" do
      RecipeIngredient.create!(recipe: recipe, ingredient: ingredient1, description: "1 tsp salt")
      RecipeIngredient.create!(recipe: recipe, ingredient: ingredient2, description: "1/2 tsp pepper")
      
      recipe.update_ingredients_count!
      expect(recipe.reload.ingredients_count).to eq(2)
    end
  end
end
