class RecipeIngredient < ApplicationRecord
  belongs_to :recipe
  belongs_to :ingredient

  validates :recipe_id, presence: true
  validates :ingredient_id, presence: true
  validates :description, presence: true

  after_create :update_recipe_ingredients_count
  after_destroy :update_recipe_ingredients_count

  private

  def update_recipe_ingredients_count # TODO: replace with a counter_cache, e.g. `belongs_to :recipe, counter_cache: true`
    recipe.update_ingredients_count!
  end
end
