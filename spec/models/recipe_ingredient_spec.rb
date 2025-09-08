require 'rails_helper'

RSpec.describe RecipeIngredient, type: :model do
  describe 'associations' do
    it 'belongs to recipe' do
      recipe_ingredient = create(:recipe_ingredient)
      expect(recipe_ingredient.recipe).to be_present
      expect(recipe_ingredient.recipe).to be_a(Recipe)
    end

    it 'belongs to ingredient' do
      recipe_ingredient = create(:recipe_ingredient)
      expect(recipe_ingredient.ingredient).to be_present
      expect(recipe_ingredient.ingredient).to be_a(Ingredient)
    end
  end

  describe 'validations' do
    it 'validates presence of recipe' do
      recipe_ingredient = RecipeIngredient.new(ingredient: create(:ingredient), description: 'test')
      expect(recipe_ingredient).not_to be_valid
      expect(recipe_ingredient.errors[:recipe]).to include("must exist")
    end

    it 'validates presence of ingredient' do
      recipe_ingredient = RecipeIngredient.new(recipe: create(:recipe, category: create(:category), cuisine: create(:cuisine)), description: 'test')
      expect(recipe_ingredient).not_to be_valid
      expect(recipe_ingredient.errors[:ingredient]).to include("must exist")
    end
  end

  describe 'factory' do
    let!(:category) { Category.create!(name: 'Main Course') }
    let!(:cuisine) { Cuisine.create!(name: 'Italian') }
    let!(:recipe) do
      Recipe.create!(
        title: 'Test Recipe',
        cook_time_minutes: 10,
        prep_time_minutes: 5,
        ratings: 4.0,
        category: category,
        cuisine: cuisine,
        author: 'Test Chef',
        image_url: 'test.jpg',
        ingredients_count: 1
      )
    end
    let!(:ingredient) { Ingredient.create!(name: 'tomato') }

    it 'creates a valid recipe ingredient' do
      recipe_ingredient = RecipeIngredient.create!(
        recipe: recipe,
        ingredient: ingredient,
        description: 'diced tomatoes'
      )

      expect(recipe_ingredient).to be_valid
      expect(recipe_ingredient.recipe).to eq(recipe)
      expect(recipe_ingredient.ingredient).to eq(ingredient)
      expect(recipe_ingredient.description).to eq('diced tomatoes')
    end

    it 'requires description but allows optional other fields' do
      recipe_ingredient = RecipeIngredient.create!(
        recipe: recipe,
        ingredient: ingredient,
        description: 'test ingredient'
      )

      expect(recipe_ingredient).to be_valid
      expect(recipe_ingredient.description).to eq('test ingredient')
    end
  end

  describe 'uniqueness' do
    let!(:category) { Category.create!(name: 'Main Course') }
    let!(:cuisine) { Cuisine.create!(name: 'Italian') }
    let!(:recipe) do
      Recipe.create!(
        title: 'Test Recipe',
        cook_time_minutes: 10,
        prep_time_minutes: 5,
        ratings: 4.0,
        category: category,
        cuisine: cuisine,
        author: 'Test Chef',
        image_url: 'test.jpg',
        ingredients_count: 1
      )
    end
    let!(:ingredient) { Ingredient.create!(name: 'tomato') }

    it 'allows multiple recipe ingredients for different recipes' do
      recipe2 = Recipe.create!(
        title: 'Another Recipe',
        cook_time_minutes: 15,
        prep_time_minutes: 8,
        ratings: 3.5,
        category: category,
        cuisine: cuisine,
        author: 'Another Chef',
        image_url: 'another.jpg',
        ingredients_count: 1
      )

      recipe_ingredient1 = RecipeIngredient.create!(
        recipe: recipe,
        ingredient: ingredient,
        description: 'tomato ingredient'
      )

      recipe_ingredient2 = RecipeIngredient.create!(
        recipe: recipe2,
        ingredient: ingredient,
        description: 'another tomato ingredient'
      )

      expect(recipe_ingredient1).to be_valid
      expect(recipe_ingredient2).to be_valid
    end

    it 'allows multiple ingredients for the same recipe' do
      ingredient2 = Ingredient.create!(name: 'cheese')

      recipe_ingredient1 = RecipeIngredient.create!(
        recipe: recipe,
        ingredient: ingredient,
        description: 'tomato ingredient'
      )

      recipe_ingredient2 = RecipeIngredient.create!(
        recipe: recipe,
        ingredient: ingredient2,
        description: 'cheese ingredient'
      )

      expect(recipe_ingredient1).to be_valid
      expect(recipe_ingredient2).to be_valid
    end
  end
end
