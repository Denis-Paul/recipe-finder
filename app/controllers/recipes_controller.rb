class RecipesController < ApplicationController
  def index
    @recipes = Recipe.all
    @ingredients_input = params[:ingredients]
    @min_rating = params[:min_rating]
    @available_ingredients = []

    if @ingredients_input.present?
      @available_ingredients = @ingredients_input.split(/[,\s]+/).map(&:strip).reject(&:blank?)
      
      if @available_ingredients.any?
        @recipes = Recipe.for_ingredients(@available_ingredients)
      end
    end

    if @min_rating.present? && @min_rating.is_a?(String) && @min_rating.strip != ""
      @recipes = @recipes.with_rating_above(@min_rating.to_f)
    end
    
    # TODO: replace custom pagination with kaminari
    page = (params[:page] || 1).to_i
    per_page = 21
    offset = (page - 1) * per_page
    
    @total_count = @recipes.count
    @total_count = @total_count.is_a?(Hash) ? @total_count.values.sum : @total_count
    
    @recipes = @recipes.order_by_relevance
                      .includes(:category, :cuisine, :ingredients, :recipe_ingredients)
                      .limit(per_page)
                      .offset(offset)
    
    @current_page = page
    @total_pages = (@total_count.to_f / per_page).ceil
    @per_page = per_page
  end

  def show
    @recipe = Recipe.find(params[:id])
    @recipe_ingredients = @recipe.recipe_ingredients.includes(:ingredient)
  end
end
