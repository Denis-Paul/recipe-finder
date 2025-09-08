class Ingredient < ApplicationRecord
  has_many :recipe_ingredients, dependent: :destroy
  has_many :recipes, through: :recipe_ingredients

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  before_save :normalize_name


  def self.find_or_create_by_normalized_name(name)
    normalized = IngredientNormalizer.normalize(name)
    return nil if normalized.blank?
    find_or_create_by(name: normalized)
  end

  private

  def normalize_name
    self.name = name.strip.downcase if name.present?
  end
end
