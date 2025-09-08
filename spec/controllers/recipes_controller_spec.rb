require 'rails_helper'

RSpec.describe RecipesController, type: :request do
  let!(:category) { create(:category) }
  let!(:cuisine) { create(:cuisine) }
  let!(:ingredient1) { create(:ingredient, name: 'tomato') }
  let!(:ingredient2) { create(:ingredient, name: 'cheese') }
  let!(:ingredient3) { create(:ingredient, name: 'pasta') }

  let!(:recipe1) do
    create(:recipe, :pasta_recipe, category: category, cuisine: cuisine).tap do |recipe|
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient1, description: 'diced tomatoes')
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient3, description: 'pasta')
      recipe.update!(ingredients_count: 2)
    end
  end

  let!(:recipe2) do
    create(:recipe, :pizza_recipe, category: category, cuisine: cuisine).tap do |recipe|
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient2, description: 'mozzarella cheese')
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient1, description: 'tomato sauce')
      recipe.update!(ingredients_count: 2)
    end
  end

  let!(:recipe3) do
    create(:recipe, title: 'Simple Cheese Dish', cook_time_minutes: 5, prep_time_minutes: 2, 
           ratings: 3.0, author: 'Chef Anna', image_url: 'cheese.jpg', ingredients_count: 1,
           category: category, cuisine: cuisine).tap do |recipe|
      create(:recipe_ingredient, recipe: recipe, ingredient: ingredient2, description: 'cheese')
    end
  end

  describe 'GET /recipes' do
    context 'without any filters' do
      it 'returns all recipes' do
        get '/recipes'
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).to include('Simple Cheese Dish')
      end

      it 'displays pagination information' do
        get '/recipes'
        expect(response.body).to include('page 1 of 1')
      end
    end

    context 'with ingredient filter' do
      it 'filters recipes by single ingredient' do
        get '/recipes', params: { ingredients: 'tomato' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).not_to include('Simple Cheese Dish')
      end

      it 'filters recipes by multiple ingredients' do
        get '/recipes', params: { ingredients: 'tomato, cheese' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).not_to include('Pasta with Tomatoes')
        expect(response.body).not_to include('Simple Cheese Dish')
      end

      it 'handles comma and space separated ingredients' do
        get '/recipes', params: { ingredients: 'tomato,cheese pasta' }
        expect(response).to have_http_status(:success)
      end

      it 'returns empty results for non-existent ingredients' do
        get '/recipes', params: { ingredients: 'nonexistent' }
        expect(response).to have_http_status(:success)
        expect(response.body).not_to include('Pasta with Tomatoes')
        expect(response.body).not_to include('Cheese Pizza')
      end

      it 'handles empty ingredient input' do
        get '/recipes', params: { ingredients: '' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).to include('Simple Cheese Dish')
      end
    end

    context 'with rating filter' do
      it 'filters recipes by minimum rating' do
        get '/recipes', params: { min_rating: '4.0' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).not_to include('Simple Cheese Dish')
      end

      it 'handles high rating filter' do
        get '/recipes', params: { min_rating: '4.5' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).not_to include('Cheese Pizza')
      end

      it 'handles empty rating filter' do
        get '/recipes', params: { min_rating: '' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).to include('Simple Cheese Dish')
      end

      it 'handles nil rating filter' do
        get '/recipes', params: { min_rating: nil }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).to include('Simple Cheese Dish')
      end
    end

    context 'with combined filters' do
      it 'applies both ingredient and rating filters' do
        get '/recipes', params: { ingredients: 'tomato', min_rating: '4.0' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Pasta with Tomatoes')
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).not_to include('Simple Cheese Dish')
      end

      it 'applies strict filtering with multiple ingredients and rating' do
        get '/recipes', params: { ingredients: 'tomato, cheese', min_rating: '4.0' }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('Cheese Pizza')
        expect(response.body).not_to include('Pasta with Tomatoes')
      end
    end

    context 'with pagination' do
      before do
        15.times do |i|
          create(:recipe, title: "Recipe #{i}", cook_time_minutes: 10, prep_time_minutes: 5,
                 ratings: 3.5, author: 'Test Chef', image_url: 'test.jpg', ingredients_count: 1,
                 category: category, cuisine: cuisine)
        end
      end

      it 'paginates results correctly' do
        get '/recipes', params: { page: 1 }
        expect(response).to have_http_status(:success)
        expect(response.body).to include('page 1 of')
      end

      it 'handles page parameter correctly' do
        get '/recipes', params: { page: '2' }
        expect(response).to have_http_status(:success)
      end

      it 'defaults to page 1 when no page specified' do
        get '/recipes'
        expect(response).to have_http_status(:success)
        expect(response.body).to include('page 1 of')
      end
    end
  end

  describe 'GET /recipes/:id' do
    it 'shows a specific recipe' do
      get "/recipes/#{recipe1.id}"
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Pasta with Tomatoes')
      expect(response.body).to include('Diced Tomatoes')
    end

    it 'returns 404 for non-existent recipe' do
      get '/recipes/99999'
      expect(response).to have_http_status(:not_found)
    end
  end
end
