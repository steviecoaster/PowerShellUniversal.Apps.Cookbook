# PowerShell Universal Cookbook App

A lightweight, single-repository cookbook application built for PowerShell Universal (PSU).
This app provides a simple recipe manager you can run inside PowerShell Universal Dashboards or as a reusable module. It includes features for adding and editing recipes, marking favorites, organizing recipes with tags (categories), and browsing/printing recipes.

## Contents

- [Key features](#key-features)
- [Screenshots](#screenshots)
- [Quick start](#quick-start)
- [Usage guide](#usage-guide)
	- [Add a recipe](#add-a-recipe)
	- [Edit, add a photo, or delete](#edit-add-a-photo-or-delete)
	- [Find and use recipes](#find-and-use-recipes)
- [Contributing](#contributing)
- [License](#license)
- [Support](#support)

## Key features

- Add, edit and save recipes (title, ingredients, steps, images, tags)
- Mark recipes as favorites and toggle favorites
- Browse recipes by tags (categories) or recent/favorite lists
- Print-friendly recipe view
- SQLite-based storage with schema and migration support

[Back to contents](#contents)

## Screenshots

**Home:** Search, recent recipes, favorites, and categories in light mode.

![Cookbook home page in light mode](docs/screenshots/home-light.png)

**Browse:** Search and filter recipes by category or favorites in dark mode.

![Recipe catalog in dark mode](docs/screenshots/browse-dark.png)

**Recipe details:** View ingredients, directions, notes, and cooking times.

![Recipe details with ingredients and directions](docs/screenshots/recipe-details.png)

**Add a recipe:** Enter the recipe details, ingredients, and directions in dark mode.

![Add recipe dialog in dark mode](docs/screenshots/add-recipe.png)

**Edit a recipe:** Update details, manage its image, or delete it.

![Edit recipe dialog in light mode](docs/screenshots/edit-recipe.png)

[Back to contents](#contents)

## Quick start

Requirements

- PowerShell 7+ (pwsh)
- PowerShell Universal (PSU) with Dashboards enabled
- SQLite3 for recipe database

Install and run inside PowerShell Universal

1. From within PowerShell Universal navigate to Platform -> Gallery
2. Search for PowerShellUniversal.Apps.Cookbook
3. Click the `Install` button.
4. Navigate to Apps -> Apps, and you'll see 'Recipe Manager'
5. Click the Browse (globe) button to open the cookbook app.

[Back to contents](#contents)

## Usage guide

### Add a recipe

1. Select **Add Recipe** on Home or Browse.
2. Enter a title. Description, source, tags, preparation and cooking times, servings, and notes are optional. Separate tags with commas, such as `dinner, pasta`.
3. Enter one ingredient per line using ordinary text. Despite the field label, do not separate the quantity, unit, and ingredient with pipes. For example:

	```text
	1 cup flour
	1/2 cup milk
	2 eggs
	salt to taste
	```

4. Enter one direction per line, without step numbers, then select **Save Recipe**.

### Edit, add a photo, or delete

Select **Edit** from a recipe card, the recent list, or the recipe details page. Update the fields and select **Save Recipe**. A recipe must be saved before you can add a photo: reopen it for editing, then select **Upload Image**. Use **Remove Image** to remove an existing photo.

Image uploads and removals take effect immediately; other recipe changes are saved when you select **Save Recipe**. To delete a recipe, select **Delete Recipe** and confirm the deletion.

### Find and use recipes

- Search from Home or Browse, or select a category on Browse to filter recipes.
- Select the star on a recipe to toggle its favorite status; use **Favorites** on Browse to show favorites.
- Open a recipe and select **Print**, then use the print button on the print-friendly page.
- Use the switch in the top bar to change between light and dark modes.

[Back to contents](#contents)

## Contributing

Pull requests are welcome. See the [contributing guide](CONTRIBUTING.md) for development and validation details.

## License

This project is licensed under the MIT License - see the [LICENSE](./LICENSE) file for details.

## Support

Open an issue in the repository for bugs, feature requests, or questions about running the app with PowerShell Universal.

[Back to contents](#contents)
