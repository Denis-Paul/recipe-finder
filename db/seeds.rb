# Use the custom rake task to import recipes
puts "Running recipe import task..."
Rake::Task['db:import_recipes'].invoke
