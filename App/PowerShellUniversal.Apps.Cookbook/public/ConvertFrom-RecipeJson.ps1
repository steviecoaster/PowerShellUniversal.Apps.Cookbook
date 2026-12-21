function ConvertFrom-RecipeJson {
    <#
    .SYNOPSIS
    Converts a Schema.org Recipe JSON object into cookbook import fields.

    .DESCRIPTION
    Accepts a JSON string or dictionary and returns normalized recipe fields,
    including an optional image URL. Tags are left empty for the user to set.

    .PARAMETER InputObject
    JSON text or a dictionary containing a Schema.org Recipe object.

    .EXAMPLE
    $params = @{ InputObject = @{ '@type' = 'Recipe'; name = 'Soup' } }
    ConvertFrom-RecipeJson @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [object]$InputObject
    )

    $request = if ($InputObject -is [string]) { ConvertFrom-Json -InputObject $InputObject -AsHashtable -ErrorAction Stop } else { $InputObject }
    if ($request -isnot [System.Collections.IDictionary]) { throw 'The request body must be a JSON object.' }
    $recipe = Find-ImportRecipe -Value $request
    if (-not $recipe) { throw 'The request must contain a Schema.org Recipe object.' }
    $title = [string]$recipe['name']
    if ([string]::IsNullOrWhiteSpace($title)) { throw 'Recipe name is required.' }

    $servings = 0
    if (@($recipe['recipeYield'])[0] -match '^\s*(\d+)') { $servings = [int]$Matches[1] }
    $imageUrl = ''
    foreach ($image in @($recipe['image'])) {
        $candidate = if ($image -is [string]) { $image }
        elseif ($image -is [System.Collections.IDictionary]) {
            if ($image['url'] -is [string] -and -not [string]::IsNullOrWhiteSpace($image['url'])) { $image['url'] }
            else { $image['contentUrl'] }
        }
        else { $null }
        if ($candidate -is [string] -and -not [string]::IsNullOrWhiteSpace($candidate)) {
            $imageUrl = $candidate.Trim()
            break
        }
    }
    return @{
        Title = $title
        Description = [string]$recipe['description']
        Source = if ($recipe['url'] -is [string]) { $recipe['url'] } else { '' }
        PrepTimeMin = ConvertTo-ImportMinute -Value $recipe['prepTime']
        CookTimeMin = ConvertTo-ImportMinute -Value $recipe['cookTime']
        Servings = $servings
        Ingredients = @($recipe['recipeIngredient'] | ForEach-Object { if ($_ -is [string]) { $_ -replace '[\r\n]+', ' ' } }) -join "`n"
        Instructions = @(Get-ImportInstruction -Value $recipe['recipeInstructions'] | ForEach-Object { $_ -replace '[\r\n]+', ' ' }) -join "`n"
        Tags = ''
        ImageUrl = $imageUrl
    }
}