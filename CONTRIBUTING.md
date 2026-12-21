# Contributing

Pull requests are welcome. Keep changes focused and add unit-friendly functions where practical. Update the schema and migration logic when changing the database schema.

## Development

- The app uses a single-file SQLite database in the cookbook data folder. The schema is in [Schema.sql](App/PowerShellUniversal.Apps.Cookbook/data/Schema.sql).
- Public functions and conversion helpers live in [public](App/PowerShellUniversal.Apps.Cookbook/public).
- The [dashboard entry point](App/PowerShellUniversal.Apps.Cookbook/dashboards/Cookbook/Cookbook.ps1) wires up the [page scripts](App/PowerShellUniversal.Apps.Cookbook/dashboards/Cookbook/pages).
- Shared app and print styles are in [styles.psd1](App/PowerShellUniversal.Apps.Cookbook/dashboards/Cookbook/styles.psd1). The app palette follows the PowerShell Universal light/dark mode switch.
- Recipe images are stored in the folder returned by `Get-RecipeImageFolder` and served through `Invoke-RecipeImageEndpoint`.

## Testing and validation

Run [Test-RecipeModal.ps1](tests/Test-RecipeModal.ps1) in a fresh PowerShell 7 process to check delete confirmation and navigation callbacks without accessing the database.

Run [Test-RecipeImportApi.ps1](tests/Test-RecipeImportApi.ps1) for import parsing and modal callbacks, [Test-RecipeImportImage.ps1](tests/Test-RecipeImportImage.ps1) for image download safeguards, [Test-RecipeStorage.ps1](tests/Test-RecipeStorage.ps1) for SQLite storage and rollback checks, and [Test-CookbookPwa.ps1](tests/Test-CookbookPwa.ps1) for PWA setup and registration. The storage and PWA tests require `sqlite3` and use temporary databases.

Run [Test-PowerShellConventions.ps1](tests/Test-PowerShellConventions.ps1) to check help, parameter attributes, argument spacing, splatted help examples, function file names, and manifest exports without executing the app.

To validate changes manually:

1. Load the app into a PowerShell Universal development instance.
2. Add and edit recipes, then verify that changes persist in the SQLite database.
3. Add a recipe image and verify that the image endpoint serves it.
4. Check affected pages in light and dark modes, including mobile layouts where relevant.

The Windows script [App/TestProject.ps1](App/TestProject.ps1) stops the PowerShell Universal service, copies the module into its repository, and starts the service again. It affects the local PSU instance; review it before use and avoid running it against a production service.

[Back to the README](README.md)