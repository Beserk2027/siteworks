# Health Kitchen (مطبخ الصحة)

Healthy recipes checked against the user's health conditions, in English and Arabic.

- 100 recipes (breakfast, mains, pasta and noodles, sandwiches and toasts, soups, salads, snacks, desserts) from Middle Eastern, European and Asian cooking, each with a photo and its own YouTube cooking video.
- 13 conditions and diets: type 2 diabetes, high blood pressure, heart health / cholesterol,
  chronic kidney disease, gout, coeliac, weight management, fatty liver,
  pregnancy, iron-deficiency anaemia, lactose intolerance, acid reflux (GERD),
  vegetarian.
- Nutrition per serving is calculated from 118 ingredients (USDA FoodData Central
  values per 100 g), then checked against simple per-serving limits taken from
  public guidance (CDC, ADA, NHLBI DASH, AHA, NIDDK, NKF, NHS, WHO, NIH ODS).
  Each condition page lists its sources.
- Weekly meal plan with automatic planning and a shopping list.
- A medical notice is shown on first launch and on every recipe.

## Money

- Free with AdMob banners on Android (test ids until the AdMob account exists).
- **Health Kitchen Pro**, a one-time Payhip licence key (`healthkitchen_pro` in
  `site/config/licences.json`): full 7-day planner, automatic week, no ads.
- Partner shop links under each recipe: `site/config/healthkitchen_links.json`.
  Entries with an empty `url` are hidden.
- Sponsored recipes: a recipe in the content file may carry `sponsor` and
  `sponsor_url`.

## Updating content without a new app release

Recipes, ingredients, limits and tips are in `tool/ingredients.py`,
`tool/recipes.py` and `tool/build_content.py`. Run

    python3 tool/build_content.py --report

It writes `assets/content.json` (bundled) and `site/config/healthkitchen.json`
(served by the website). Installed apps download the website copy in the
background and use it when its `version` is at least the bundled one.
