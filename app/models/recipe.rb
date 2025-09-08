class Recipe < ApplicationRecord
  belongs_to :category
  belongs_to :cuisine, optional: true
  has_many :recipe_ingredients, dependent: :destroy
  has_many :ingredients, through: :recipe_ingredients

  validates :title, presence: true

  scope :with_rating_above, ->(min_rating) { where('ratings >= ?', min_rating) }
  scope :order_by_relevance, -> { order(ingredients_count: :asc) }
  scope :for_ingredients, ->(ingredient_names) {
    normalized_names = ingredient_names.map { |name| IngredientNormalizer.normalize(name) }
    recipe_ids = joins(:ingredients)
      .where(ingredients: { name: normalized_names })
      .group('recipes.id')
      .having('COUNT(DISTINCT ingredients.id) >= ?', normalized_names.size)
      .pluck(:id)
    where(id: recipe_ids)
  }

  def total_time_minutes
    (cook_time_minutes || 0) + (prep_time_minutes || 0)
  end

  def update_ingredients_count!
    update!(ingredients_count: ingredients.count)
  end
end
