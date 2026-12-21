<#
.SYNOPSIS
Imports a Schema.org recipe JSON object through a PowerShell Universal endpoint.

.DESCRIPTION
Reads the endpoint's JSON request body, imports the recipe, and returns its ID.
An image failure leaves the recipe saved and includes a warning in the response.
Register this script as an authenticated POST endpoint in PowerShell Universal.

.EXAMPLE
$params = @{ Url = '/cookbook/import/json'; Method = 'POST'; Path = 'Import-RecipeJsonApi.ps1'; Authentication = $true }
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
    $recipe = ConvertFrom-RecipeJson -InputObject $Body -ErrorAction Stop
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