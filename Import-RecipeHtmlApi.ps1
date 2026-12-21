<#
.SYNOPSIS
Imports a recipe from HTML through a PowerShell Universal endpoint.

.DESCRIPTION
Reads a JSON request body containing an html property and imports the first
Schema.org Recipe JSON-LD object. An image failure leaves the recipe saved and
includes a warning in the response. Register this script as an authenticated
POST endpoint in PowerShell Universal.

.EXAMPLE
$params = @{ Url = '/cookbook/import/html'; Method = 'POST'; Path = 'Import-RecipeHtmlApi.ps1'; Authentication = $true }
New-PSUEndpoint @params
#>
try {
    Import-Module PowerShellUniversal.Apps.Cookbook -ErrorAction Stop
}
catch {
    Write-Warning "Recipe import module failed to load: $($_.Exception.Message)"
    New-PSUApiResponse -StatusCode 500 -ContentType 'application/json' -Body '{"error":"Recipe import failed."}'
    return
}

try {
    $request = if ($Body -is [string]) { ConvertFrom-Json -InputObject $Body -AsHashtable -ErrorAction Stop } else { $Body }
    if ($request -isnot [System.Collections.IDictionary] -or -not $request['html']) { throw 'The request body must contain an html property.' }
    $parsedRecipe = ConvertFrom-RecipeHtml -Html ([string]$request['html']) -ErrorAction Stop
    $recipe = ConvertFrom-RecipeJson -InputObject $parsedRecipe -ErrorAction Stop
}
catch {
    New-PSUApiResponse -StatusCode 400 -ContentType 'application/json' -Body (@{ error = $_.Exception.Message } | ConvertTo-Json -Compress)
    return
}

try {
    $imageWarnings = @()
    $recipeId = Import-Recipe -Recipe $recipe -WarningVariable imageWarnings -WarningAction SilentlyContinue -ErrorAction Stop
    $result = @{ recipeId = $recipeId }
    if ($imageWarnings.Count -gt 0) { $result.warning = 'Recipe imported, but its image could not be saved.' }
    New-PSUApiResponse -StatusCode 201 -ContentType 'application/json' -Body ($result | ConvertTo-Json -Compress)
}
catch {
    Write-Warning "Recipe import failed: $($_.Exception.Message)"
    New-PSUApiResponse -StatusCode 500 -ContentType 'application/json' -Body '{"error":"Recipe import failed."}'
}