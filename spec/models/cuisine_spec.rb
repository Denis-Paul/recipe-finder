require 'rails_helper'

RSpec.describe Cuisine, type: :model do
  describe 'associations' do
    it 'has many recipes' do
      cuisine = create(:cuisine)
      recipe1 = create(:recipe, cuisine: cuisine, category: create(:category))
      recipe2 = create(:recipe, cuisine: cuisine, category: create(:category))
      
      expect(cuisine.recipes).to include(recipe1, recipe2)
    end
  end

  describe 'validations' do
    it 'validates presence of name' do
      cuisine = Cuisine.new
      expect(cuisine).not_to be_valid
      expect(cuisine.errors[:name]).to include("can't be blank")
    end

    it 'validates uniqueness of name' do
      create(:cuisine, name: 'Test Cuisine')
      duplicate = Cuisine.new(name: 'Test Cuisine')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to include("has already been taken")
    end
  end

  describe 'factory' do
    it 'creates a valid cuisine' do
      cuisine = create(:cuisine)
      expect(cuisine).to be_valid
      expect(cuisine.name).to match(/Cuisine \d+/)
    end
  end

  describe 'associations behavior' do
    let!(:cuisine) { create(:cuisine, :mexican) }
    let!(:category) { create(:category) }

    it 'can have multiple recipes' do
      recipe1 = create(:recipe, title: 'Tacos', category: category, cuisine: cuisine)
      recipe2 = create(:recipe, title: 'Quesadillas', category: category, cuisine: cuisine)

      expect(cuisine.recipes).to include(recipe1, recipe2)
      expect(cuisine.recipes.count).to eq(2)
    end

    it 'destroys associated recipes when deleted' do
      recipe = create(:recipe, category: category, cuisine: cuisine)

      expect {
        cuisine.destroy!
      }.to change { Recipe.count }.by(-1)
    end
  end
end
