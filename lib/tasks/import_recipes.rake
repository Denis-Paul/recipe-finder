namespace :db do
  desc "Import recipes from the recipes-en.json file"
  task import_recipes: :environment do
    require "json"

    file_path = Rails.root.join("db/data/recipes-en.json")
    abort "Missing data file: #{file_path}" unless File.exist?(file_path)

    puts "Starting recipe import from #{file_path}..."
    raw_data = JSON.parse(File.read(file_path))
    record_count = 0

    ActiveRecord::Base.transaction do
      puts "Clearing existing recipe data..."
      RecipeIngredient.destroy_all
      Recipe.destroy_all
      Ingredient.destroy_all
      Category.destroy_all
      Cuisine.destroy_all

      default_category = Category.find_or_create_by!(name: "Uncategorized")
      default_cuisine = Cuisine.find_or_create_by!(name: "General")

      puts "Processing #{raw_data.count} recipes..."
      raw_data.each do |recipe_hash|
        begin
          title = recipe_hash["title"].presence
          next unless title

          category = recipe_hash["category"].present? ? Category.find_or_create_by!(name: recipe_hash["category"]) : default_category
          cuisine = recipe_hash["cuisine"].present? ? Cuisine.find_or_create_by!(name: recipe_hash["cuisine"]) : default_cuisine

          recipe = Recipe.create!(
            title: title, cook_time_minutes: recipe_hash["cook_time"], prep_time_minutes: recipe_hash["prep_time"],
            ratings: recipe_hash["ratings"], image_url: recipe_hash["image"], author: recipe_hash["author"],
            instructions: Array(recipe_hash["instructions"]).join("\n"), category: category, cuisine: cuisine
          )

          Array(recipe_hash["ingredients"]).each do |ingredient_string|
            normalized_name = IngredientNormalizer.normalize(ingredient_string)
            next if normalized_name.blank?
            
            ingredient = Ingredient.find_or_create_by!(name: normalized_name)
            
            RecipeIngredient.find_or_create_by!(recipe: recipe, ingredient: ingredient) do |recipe_ingredient|
              recipe_ingredient.description = ingredient_string
            end
          end

          record_count += 1
          puts "Processed #{record_count} of #{raw_data.count} recipes..." if record_count % 500 == 0
        rescue => e
          Rails.logger.warn("Skipping recipe '#{title}' due to error: #{e.message}")
        end
      end
    end

    puts "\nImport completed successfully!"
    puts "---"
    puts "Final Counts: - #{Recipe.count} Recipes, #{Ingredient.count} Unique Ingredients"
    puts "---"
  end
end
