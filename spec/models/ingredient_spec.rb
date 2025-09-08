require 'rails_helper'

RSpec.describe Ingredient, type: :model do
  describe 'associations' do
    it 'has many recipe_ingredients' do
      ingredient = create(:ingredient)
      recipe = create(:recipe, category: create(:category), cuisine: create(:cuisine))
      recipe_ingredient = create(:recipe_ingredient, ingredient: ingredient, recipe: recipe)
      
      expect(ingredient.recipe_ingredients).to include(recipe_ingredient)
    end

    it 'has many recipes through recipe_ingredients' do
      ingredient = create(:ingredient)
      recipe = create(:recipe, category: create(:category), cuisine: create(:cuisine))
      create(:recipe_ingredient, ingredient: ingredient, recipe: recipe)
      
      expect(ingredient.recipes).to include(recipe)
    end
  end

  describe 'validations' do
    it 'validates presence of name' do
      ingredient = Ingredient.new
      expect(ingredient).not_to be_valid
      expect(ingredient.errors[:name]).to include("can't be blank")
    end

    it 'validates uniqueness of name' do
      create(:ingredient, name: 'Test Ingredient')
      duplicate = Ingredient.new(name: 'Test Ingredient')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to include("has already been taken")
    end
  end

  describe 'factory' do
    it 'creates a valid ingredient' do
      ingredient = create(:ingredient)
      expect(ingredient).to be_valid
      expect(ingredient.name).to eq('tomato')
    end
  end

  describe 'associations behavior' do
    let!(:ingredient) { create(:ingredient) }
    let!(:category) { create(:category) }
    let!(:cuisine) { create(:cuisine) }
    let!(:recipe) { create(:recipe, category: category, cuisine: cuisine) }

    it 'can be associated with recipes through recipe_ingredients' do
      recipe_ingredient = create(:recipe_ingredient, recipe: recipe, ingredient: ingredient)

      expect(ingredient.recipes).to include(recipe)
      expect(ingredient.recipe_ingredients).to include(recipe_ingredient)
    end

    it 'destroys associated recipe_ingredients when deleted' do
      recipe_ingredient = create(:recipe_ingredient, recipe: recipe, ingredient: ingredient)

      expect {
        ingredient.destroy!
      }.to change { RecipeIngredient.count }.by(-1)
    end
  end
end
