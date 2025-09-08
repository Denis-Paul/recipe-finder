# Recipe Finder Application

A Ruby on Rails application that helps users find recipes based on ingredients they have available at home.

## User Stories

### 1. Core Search: As a home cook, I want to find recipes that use ALL my available ingredients
**Acceptance Criteria:**
- I can enter multiple ingredients in a search box (comma or space separated)
- The system shows me only recipes that can be made with ALL the ingredients I have
- I don't see recipes that require ingredients I don't have
- The search handles ingredient variations (e.g., "tomato" matches "tomatoes")
- Results load quickly even with large recipe datasets

### 2. Recipe Details: As a user, I want to see complete recipe information to cook successfully
**Acceptance Criteria:**
- I can click on any recipe to see full details including instructions
- The recipe page shows complete ingredient list with original quantities/descriptions
- I can see prep time, cook time, ratings, category, and cuisine information
- I can see the recipe author and total ingredient count
- The layout is clean and easy to read on mobile devices

### 3. Relevant Results: As a busy cook, I want recipes sorted by simplicity and practicality
**Acceptance Criteria:**
- Search results are ordered by fewest total ingredients first (simpler recipes)
- When browsing without search, I see recipes ordered by simplicity
- Each recipe card shows key information: rating, time, category, cuisine
- I can quickly scan ingredient previews to assess recipe complexity
- The interface provides example searches to get started quickly

## Technical Implementation

### Architecture Decisions

**Database Schema:**
- **Recipes Table**: Stores recipe metadata (title, cook_time_minutes, prep_time_minutes, ratings, image_url, author, instructions, category_id, cuisine_id, ingredients_count)
- **Ingredients Table**: Normalized ingredient names to avoid duplicates and enable efficient searching
- **RecipeIngredients Join Table**: Links recipes to ingredients with original quantity descriptions
- **Categories & Cuisines Tables**: Organize recipes by type and origin

**Ingredient Matching Algorithm:**
- Uses IngredientNormalizer service to clean and standardize ingredient names
- Handles common variations (plurals, measurements, descriptors)
- Only shows recipes where ALL user ingredients are available
- Results optimized for performance with proper indexing

**Data Processing:**
- Custom rake task `db:import_recipes` handles large JSON datasets efficiently
- Intelligent ingredient normalization removes quantities and descriptors
- Creates normalized ingredient names for accurate matching

### Technology Stack
- **Backend**: Ruby on Rails 7.2
- **Database**: PostgreSQL with an indexed and normalized schema for efficient ingredient matching and full-text search
- **Frontend**: Server-rendered HTML with responsive CSS
- **Data Source**: AllRecipes.com recipe dataset

### Key Features
- Intelligent ingredient normalization and matching
- Relevance-based recipe scoring and ranking
- Mobile-responsive design
- Fast search performance with database indexing
- Clean, intuitive user interface

# Recipe Finder Application

**Live Application:** -

## Setup Instructions

1. **Install dependencies:**
   ```bash
   bundle install
   ```

2. **Setup database:**
   ```bash
   rails db:create
   rails db:migrate
   ```

3. **Seed with recipe data:**
   ```bash
   rails db:seed
   ```

4. **Start the server:**
   ```bash
   rails server
   ```

5. **Visit the application:**
   Open http://localhost:3000 in your browser

## Usage

- Enter ingredients you have available (e.g., "chicken, rice, onions")
- View recipes that use ALL your ingredients
- Results are sorted by simplicity (fewest total ingredients)
- Click any recipe to see full details, instructions, and ingredient list
- Use example searches to get started quickly

---

# Problem statement

### _It's dinner time!_ Create an application that helps users find the most relevant recipes that they can prepare with the ingredients that they have at home

## Objective

Deliver a prototype web application to answer the above problem statement.

__✅ Must have's__

- A back-end with Ruby on Rails (If you don't know Ruby on Rails, refer to the FAQ)
- A SQL-compliant relational database
- A well-thought user experience

__🚫 Don'ts__

- Excessive effort in styling
- Features which don't directly answer the above statement
- Over-engineer your prototype

## Deliverable

- The codebase should be pushed on the current GitHub private repository.
- 2 or 3 user stories that address the statement in your repo's `README.md`.
- The application accessible online (a personal server, fly.io or something else).
- Submission of the above via [this form](https://forms.gle/siH7Rezuq2V1mUJGA).
- If you're on Mac, make sure your browser has [permission to share the screen](https://support.apple.com/en-al/guide/mac-help/mchld6aa7d23/mac).


## Data

Please start from the following dataset to perform the assignment:
[english-language recipes](https://pennylane-interviewing-assets-20220328.s3.eu-west-1.amazonaws.com/recipes-en.json.gz) scraped from www.allrecipes.com with [recipe-scrapers](https://github.com/hhursev/recipe-scrapers)

Download it with this command if the above link doesn't work:
```sh textWrap
wget https://pennylane-interviewing-assets-20220328.s3.eu-west-1.amazonaws.com/recipes-en.json.gz && gzip -dc recipes-en.json.gz > recipes-en.json
```

## FAQ

<details>
<summary><i>I'm a back-end developer or don't know React, what do I do?</i></summary>

Just make the simplest UI, style isn't important and server rendered HTML pages will do!
</details>

<details>
<summary><i>Can I have a time extension for the test?</i></summary>

No worries, we know that unforeseen events happen, simply reach out to the recruiter you've been
talking with to discuss this.
</details>

<details>
<summary><i>Can I transform the dataset before seeding it in the DB</i></summary>

Absolutely, feel free to post-process the dataset as needed to fit your needs.
</details>

<details>
<summary><i>Should I rather implement option X or option Y</i></summary>

That decision is up to you and part of the challenge. Please document your choice
to be able to explain your reflexion and choice to your interviewer for the
challenge debrief.
</details>

<details>
<summary><i>I tried to make it available online but can't make it work</i></summary>

Don't overinvest time (or money) on this if you really can't figure it out and we'll
assess over your local version. Please make sure everything is working smoothly
locally before your debrief interview.
</details>

<details>
<summary><i>I don't know <b>Ruby on Rails</b></i></summary>

That probably means you're applying for a managerial position, so it's fine to
pick another language of your choice to perform this task.
</details>
