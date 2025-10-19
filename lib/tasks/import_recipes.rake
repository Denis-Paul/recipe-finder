namespace :db do
  desc "Import recipes from the recipes-en.json file with memory-efficient processing"
  task import_recipes: :environment do
    require "json"

    file_path = Rails.root.join("db/data/recipes-en.json")
    abort "Missing data file: #{file_path}" unless File.exist?(file_path)

    puts "Starting recipe import from #{file_path}..."
    record_count = 0
    batch_size = 50

    puts "Clearing existing recipe data..."
    # destroy_all instantiates every ActiveRecord object and runs its callbacks, which is very slow for thousands of records. 
    RecipeIngredient.delete_all
    Recipe.delete_all
    Ingredient.delete_all
    Category.delete_all
    Cuisine.delete_all

    default_category = Category.create!(name: "Uncategorized")
    default_cuisine = Cuisine.create!(name: "General")

    category_cache = { "Uncategorized" => default_category }
    cuisine_cache = { "General" => default_cuisine }
    ingredient_cache = {}

    puts "Processing recipes in batches of #{batch_size}..."

    File.open(file_path, 'r') do |file|
      json_data = JSON.parse(file.read)
      puts "Found #{json_data.size} recipes to process..."
      
      json_data.each_slice(batch_size) do |recipe_batch|
        puts "Processing batch of #{recipe_batch.size} recipes..."
        recipe_batch.each do |recipe_hash|
            begin
              title = recipe_hash["title"].presence
              unless title
                puts "Skipping recipe with no title: #{recipe_hash.inspect[0..100]}"
                next
              end
              puts "Processing recipe: #{title}" if record_count < 5  # Debug first 5

              category_name = recipe_hash["category"].presence || "Uncategorized"
              category = category_cache[category_name] ||= Category.find_or_create_by!(name: category_name)
              
              cuisine_name = recipe_hash["cuisine"].presence || "General"
              cuisine = cuisine_cache[cuisine_name] ||= Cuisine.find_or_create_by!(name: cuisine_name)

              recipe = Recipe.create!(
                title: title,
                cook_time_minutes: recipe_hash["cook_time"],
                prep_time_minutes: recipe_hash["prep_time"],
                ratings: recipe_hash["ratings"],
                image_url: recipe_hash["image"],
                author: recipe_hash["author"],
                instructions: Array(recipe_hash["instructions"]).join("\n"),
                category: category,
                cuisine: cuisine
              )

              Array(recipe_hash["ingredients"]).each do |ingredient_string|
                normalized_name = IngredientNormalizer.normalize(ingredient_string)
                next if normalized_name.blank?
                
                ingredient = ingredient_cache[normalized_name] ||= Ingredient.find_or_create_by!(name: normalized_name)
                
                RecipeIngredient.find_or_create_by!(
                  recipe: recipe,
                  ingredient: ingredient
                ) do |recipe_ingredient|
                  recipe_ingredient.description = ingredient_string
                end
              end

              record_count += 1
              puts "Successfully created recipe #{record_count}: #{title}" if record_count <= 5
          rescue => e
            puts "ERROR processing recipe '#{title}': #{e.message}"
            Rails.logger.warn("Skipping recipe '#{title}' due to error: #{e.message}")
          end
        end

        GC.start
        
        puts "Processed #{record_count} recipes..." if record_count % 500 == 0
      end
    end

    puts "\nImport completed successfully!"
    puts "---"
    puts "Final Counts: #{Recipe.count} Recipes, #{Ingredient.count} Unique Ingredients"
    puts "Categories: #{Category.count}, Cuisines: #{Cuisine.count}"
    puts "---"
  end
end
