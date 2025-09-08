require 'rails_helper'

RSpec.describe Category, type: :model do
  describe 'associations' do
    it 'has many recipes' do
      category = create(:category)
      recipe1 = create(:recipe, category: category, cuisine: create(:cuisine))
      recipe2 = create(:recipe, category: category, cuisine: create(:cuisine))
      
      expect(category.recipes).to include(recipe1, recipe2)
    end
  end

  describe 'validations' do
    it 'validates presence of name' do
      category = Category.new
      expect(category).not_to be_valid
      expect(category.errors[:name]).to include("can't be blank")
    end

    it 'validates uniqueness of name' do
      create(:category, name: 'Test Category')
      duplicate = Category.new(name: 'Test Category')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to include("has already been taken")
    end
  end

  describe 'factory' do
    it 'creates a valid category' do
      category = create(:category)
      expect(category).to be_valid
      expect(category.name).to match(/Category \d+/)
    end
  end

  describe 'associations behavior' do
    let!(:category) { create(:category, :dessert) }
    let!(:cuisine) { create(:cuisine, :french) }

    it 'can have multiple recipes' do
      recipe1 = create(:recipe, title: 'Chocolate Cake', category: category, cuisine: cuisine)
      recipe2 = create(:recipe, title: 'Apple Pie', category: category, cuisine: cuisine)

      expect(category.recipes).to include(recipe1, recipe2)
      expect(category.recipes.count).to eq(2)
    end

    it 'destroys associated recipes when deleted' do
      recipe = create(:recipe, category: category, cuisine: cuisine)

      expect {
        category.destroy!
      }.to change { Recipe.count }.by(-1)
    end
  end
end
