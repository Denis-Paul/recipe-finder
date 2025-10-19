class IngredientNormalizer # TODO: define it as a module
  # TODO: move list into its own database table; allow the list to be managed dynamically through an admin interface
  CORE_INGREDIENTS = %w[
    all-purpose flour whole wheat flour self-rising flour bread flour
    baking powder baking soda brown sugar confectioners sugar
    olive oil vegetable oil cooking spray
    vanilla extract almond extract lemon extract
    red onion yellow onion white onion green onion
    garlic powder onion powder chili powder cayenne pepper black pepper
    sea salt kosher salt
    cream cheese sour cream heavy cream whipping cream
    chicken broth beef broth vegetable broth
    chicken breast chicken thigh ground beef pork sausage
    soy sauce worcestershire sauce tomato sauce
    biscuit dough
    flour sugar salt pepper oil butter egg milk water cheese yeast
    onion garlic basil chicken beef pork fish potato tomato
    carrot celery lemon lime berry salmon rice pasta
    buttermilk cornmeal syrup mustard vinegar
  ].freeze
  MEASUREMENTS = %w[cup cups tablespoon tablespoons teaspoon teaspoons ounce ounces pound pounds].freeze
  DESCRIPTORS = %w[fresh frozen dried chopped diced minced sliced large small ground whole].freeze
  FRACTIONS = { '½' => '1/2', '⅓' => '1/3', '⅔' => '2/3', '¼' => '1/4', '¾' => '3/4' }.freeze

  class << self
    def normalize(ingredient_string)
      return nil if ingredient_string.blank?

      cleaned = initial_cleanup(ingredient_string)
      
      core_phrase = find_core_phrase(cleaned)
      return core_phrase.singularize if core_phrase.present?
      
      keyword = extract_keyword(cleaned)
      
      keyword.present? ? keyword.singularize : nil
    end

    private

    def initial_cleanup(text)
      cleaned = text.to_s.downcase
      FRACTIONS.each { |k, v| cleaned.gsub!(k, v) }
      cleaned.gsub!(/\([^)]*\)/, '') # Remove parentheticals
      cleaned
    end

    def find_core_phrase(text)
      CORE_INGREDIENTS.find { |phrase| text.include?(phrase) }
    end

    def extract_keyword(text)
      words = text.split
      
      meaningful_words = words.reject do |word|
        MEASUREMENTS.include?(word) || DESCRIPTORS.include?(word) || word.match?(/^\d+([\/\.]\d+)?$/)
      end
      
      cleaned = meaningful_words.join(' ').gsub(/[,\-\.\:\;]/, ' ').squeeze(' ').strip
      return nil if cleaned.blank?
    
      final_words = cleaned.split
      head_word = final_words.reverse.find { |word| CORE_INGREDIENTS.include?(word.singularize) }
      
      if head_word
        head_word_index = final_words.index(head_word)
        modifier_index = head_word_index - 1
        
        if modifier_index >= 0
          return "#{final_words[modifier_index]} #{head_word}"
        else
          return head_word
        end
      end
      
      final_words.last(2).join(' ')
    end
  end
end
