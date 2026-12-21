# PowerShell Universal Cookbook App

A lightweight, single-repository cookbook application built for PowerShell Universal (PSU).
This app provides a simple recipe manager you can run inside PowerShell Universal Dashboards or as a reusable module. It includes features for adding and editing recipes, marking favorites, organizing recipes with tags (categories), and browsing/printing recipes.

## Contents

- [Key features](#key-features)
- [Screenshots](#screenshots)
- [Quick start](#quick-start)
- [Install on Android and iPhone](#install-on-android-and-iphone)
- [Usage guide](#usage-guide)
	- [Add a recipe](#add-a-recipe)
	- [Import a recipe](#import-a-recipe)
	- [Edit, add a photo, or delete](#edit-add-a-photo-or-delete)
	- [Find and use recipes](#find-and-use-recipes)
- [Recipe import API](#recipe-import-api)
- [Contributing](#contributing)
- [License](#license)
- [Support](#support)

## Key features

- Add, edit and save recipes (title, ingredients, steps, images, tags)
- Mark recipes as favorites and toggle favorites
- Browse recipes by tags (categories) or recent/favorite lists
- Print-friendly recipe view
- Installable Android and iPhone home-screen app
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

**Import a recipe:** Enter a supported recipe URL or paste recipe HTML or JSON.

![Recipe import dialog showing supported sites](docs/screenshots/import-url.png)

**Review an import:** Check and edit the recipe details before importing.

![Recipe import review dialog with a sample recipe](docs/screenshots/import-review.png)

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

## Install on Android and iPhone

### Android

1. In Chrome on the phone, open your PSU server's `/cookbook/home` URL over HTTPS and sign in if prompted.
2. Open Chrome's three-dot menu and select **Install app** or **Add to Home screen**, then follow the prompts.
3. Open **Kitchen Library** from the phone's home screen.

### iPhone

1. In Safari on the iPhone, open your PSU server's `/cookbook/home` URL over HTTPS and sign in if prompted.
2. Tap **Share**, then **Add to Home Screen**.
3. Enable **Open as Web App** if offered, then tap **Add**.
4. Open **Kitchen Library** from the phone's home screen.

The installed app uses the same PSU server and recipes as the browser and requires an internet connection. You may need to sign in separately when opening the installed app. Menu wording can vary by browser or operating system version.

The module maintains its manifest, script, and icons in a `pwa` directory beside the database. Its PSU configuration publishes only that directory at `/cookbook-assets/`. On Windows, the default is `C:\ProgramData\Cookbook\pwa`; on Linux, it is `$HOME/cookbook/pwa`. The files in that directory are public app assets and may be updated from the module; do not put the database or private files there. If installation is unavailable, check that PSU loaded the module's published-folder configuration and can serve `/cookbook-assets/manifest.webmanifest`.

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

### Import a recipe

1. Select **Import Recipe** on Home or Browse.
2. Enter a recipe URL from a listed site, or paste recipe HTML or Schema.org Recipe JSON. Select **Preview**.
3. Review or edit the imported fields, then select **Import Recipe**. Each import creates a new recipe. Tags are not imported automatically; you can enter your own in the review screen.

When a recipe includes an image, its URL appears in the review screen. Clear it to skip the image. Images are downloaded only from supported HTTPS hosts, with a 5 MB limit; if an image cannot be imported, the recipe is saved and a warning is shown.

The dialog lists sites tested with direct URL fetching. Individual pages can change, block requests, or redirect. For a redirect, use the final URL shown in your browser; for blocked sites, paste the page HTML instead. URL imports accept only the listed HTTPS hosts and do not follow redirects.

### Edit, add a photo, or delete

Select **Edit** from a recipe card, the recent list, or the recipe details page. Update the fields and select **Save Recipe**. A recipe must be saved before you can add a photo: reopen it for editing, then select **Upload Image**. Use **Remove Image** to remove an existing photo.

Image uploads and removals take effect immediately; other recipe changes are saved when you select **Save Recipe**. To delete a recipe, select **Delete Recipe** and confirm the deletion.

### Find and use recipes

- Search from Home or Browse, or select a category on Browse to filter recipes.
- Select the star on a recipe to toggle its favorite status; use **Favorites** on Browse to show favorites.
- Open a recipe and select **Print**, then use the print button on the print-friendly page.
- Use the switch in the top bar to change between light and dark modes.

[Back to contents](#contents)

## Recipe import API

To preview or import a recipe from a trusted URL in PowerShell, use the module directly:

```powershell
$params = @{
	Url = 'https://www.kingarthurbaking.com/recipes/banana-bread-recipe'
	Preview = $true
}
Import-RecipeFromUrl @params
$params.Remove('Preview')
Import-RecipeFromUrl @params
```

The preview returns parsed fields without saving; importing creates a new recipe and returns its ID. Pages must include Schema.org Recipe JSON-LD. Some sites block automated requests, including with HTTP 403; for those, use HTML obtained in your browser instead. URL fetching is intended for trusted PowerShell callers only: it is not safe to expose this function directly to untrusted users or an HTTP endpoint because it can access the server's network.

[Import-RecipeJsonApi.ps1](Import-RecipeJsonApi.ps1) and [Import-RecipeHtmlApi.ps1](Import-RecipeHtmlApi.ps1) are optional standalone PSU endpoints. Their import helpers ship with the cookbook module. Install the module and copy the endpoint scripts to the PSU repository's `.universal` directory. Add the following to that directory's endpoint configuration, and restrict access to an appropriate PSU role where possible:

```powershell
$endpoint = @{
	Url = '/cookbook/import/json'
	Method = 'POST'
	Path = 'Import-RecipeJsonApi.ps1'
	Authentication = $true
}
New-PSUEndpoint @endpoint
$endpoint.Url = '/cookbook/import/html'
$endpoint.Path = 'Import-RecipeHtmlApi.ps1'
New-PSUEndpoint @endpoint
```

Send a JSON request with a Schema.org `Recipe` object. The endpoint creates a new recipe on every request and returns HTTP 201 with its `recipeId`. It imports the name, description, URL, preparation and cooking durations, yield, ingredients, and instructions. Durations use ISO 8601 (for example, `PT30M`); the first number in the yield is used as the servings count. Tags are not imported automatically. If a supported image cannot be downloaded, the recipe is still saved and the response includes a `warning`.

```powershell
$recipe = @{
	'@type' = 'Recipe'
	name = 'Tomato soup'
	prepTime = 'PT10M'
	recipeYield = '4 servings'
	recipeIngredient = @('2 tomatoes', '1 cup water')
	recipeInstructions = @(@{ '@type' = 'HowToStep'; text = 'Simmer until tender.' })
}
$request = @{
	Uri = 'https://your-psu-server/cookbook/import/json'
	Method = 'POST'
	ContentType = 'application/json'
	Headers = @{ Authorization = "Bearer $token" }
	Body = ($recipe | ConvertTo-Json -Depth 10)
}
Invoke-RestMethod @request
```

To import HTML, send `{ "html": "..." }` as the JSON body to `/cookbook/import/html`. The importer extracts the first Schema.org Recipe from an `application/ld+json` script, including recipes in `@graph` and nested instruction sections. It does not fetch URLs, parse arbitrary page layouts, or execute JavaScript. Supply the HTML yourself from a trusted source. Invalid or unsupported input returns HTTP 400; storage failures return HTTP 500 and trigger best-effort cleanup of the newly created recipe.

[Back to contents](#contents)

## Contributing

Pull requests are welcome. See the [contributing guide](CONTRIBUTING.md) for development and validation details.

## License

This project is licensed under the MIT License - see the [LICENSE](./LICENSE) file for details.

## Support

Open an issue in the repository for bugs, feature requests, or questions about running the app with PowerShell Universal.

[Back to contents](#contents)
