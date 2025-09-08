require 'rails_helper'

RSpec.describe 'Recipes', type: :request do
  let!(:category) { create(:category) }
  let!(:cuisine) { create(:cuisine) }
  let!(:ingredient1) { create(:ingredient, name: 'tomato') }
  let!(:ingredient2) { create(:ingredient, name: 'cheese') }

  let!(:recipe1) do
    create(:recipe, :pasta_recipe, category: category, cuisine: cuisine, ingredients_count: 1).tap do |recipe|
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient1, description: 'diced tomatoes')
    end
  end

  let!(:recipe2) do
    create(:recipe, :pizza_recipe, category: category, cuisine: cuisine, ingredients_count: 2).tap do |recipe|
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient2, description: 'mozzarella cheese')
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient1, description: 'tomato sauce')
    end
  end

  describe 'GET /recipes' do
    it 'returns successful response' do
      get '/recipes'
      expect(response).to have_http_status(:success)
    end

    it 'displays all recipes without filters' do
      get '/recipes'
      expect(response.body).to include('Pasta with Tomatoes')
      expect(response.body).to include('Cheese Pizza')
    end

    it 'filters recipes by ingredients' do
      get '/recipes', params: { ingredients: 'tomato' }
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Pasta with Tomatoes')
      expect(response.body).to include('Cheese Pizza')
    end

    it 'filters recipes by rating' do
      get '/recipes', params: { min_rating: '4.2' }
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Pasta with Tomatoes')
      expect(response.body).not_to include('Cheese Pizza')
    end

    it 'combines ingredient and rating filters' do
      get '/recipes', params: { ingredients: 'cheese', min_rating: '4.0' }
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Cheese Pizza')
      expect(response.body).not_to include('Pasta with Tomatoes')
    end

    it 'handles pagination' do
      get '/recipes', params: { page: '1' }
      expect(response).to have_http_status(:success)
      expect(response.body).to include('page 1 of')
    end

    it 'displays search form elements' do
      get '/recipes'
      expect(response.body).to include('Enter ingredients (e.g., chicken, tomatoes, onions)')
      expect(response.body).to include('Any Rating')
      expect(response.body).to include('Find Recipes')
      expect(response.body).to include('Reset')
    end
  end

  describe 'GET /recipes/:id' do
    it 'returns successful response for existing recipe' do
      get "/recipes/#{recipe1.id}"
      expect(response).to have_http_status(:success)
    end

    it 'displays recipe details' do
      get "/recipes/#{recipe1.id}"
      expect(response.body).to include('Pasta with Tomatoes')
      expect(response.body).to include('20 min')
      expect(response.body).to include('10 min')
      expect(response.body).to include('4.5')
    end

    it 'displays recipe ingredients' do
      get "/recipes/#{recipe2.id}"
      expect(response.body).to include('Mozzarella Cheese')
      expect(response.body).to include('Tomato Sauce')
    end

    it 'returns 404 for non-existent recipe' do
      get '/recipes/99999'
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'search functionality' do
    it 'handles empty search gracefully' do
      get '/recipes', params: { ingredients: '' }
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Pasta with Tomatoes')
      expect(response.body).to include('Cheese Pizza')
    end

    it 'handles whitespace-only search' do
      get '/recipes', params: { ingredients: '   ' }
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Pasta with Tomatoes')
      expect(response.body).to include('Cheese Pizza')
    end

    it 'handles non-existent ingredients' do
      get '/recipes', params: { ingredients: 'nonexistent' }
      expect(response).to have_http_status(:success)
      expect(response.body).not_to include('Pasta with Tomatoes')
      expect(response.body).not_to include('Cheese Pizza')
    end

    it 'handles multiple ingredient formats' do
      get '/recipes', params: { ingredients: 'tomato,cheese' }
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Cheese Pizza')
      expect(response.body).not_to include('Pasta with Tomatoes')
    end
  end

  describe 'UI elements' do
    it 'includes CSS stylesheets' do
      get '/recipes'
      expect(response.body).to include('recipes-')
    end

    it 'includes fallback images' do
      get '/recipes'
      expect(response.body).to include('onerror=')
    end

    it 'includes pagination controls when needed' do
      # Create enough recipes to trigger pagination
      25.times do |i|
        create(:recipe, title: "Test Recipe #{i}", cook_time_minutes: 10, prep_time_minutes: 5,
               ratings: 3.5, author: 'Test Chef', image_url: 'test.jpg', ingredients_count: 1,
               category: category, cuisine: cuisine)
      end

      get '/recipes'
      expect(response.body).to include('Next →')
    end
  end
end
