function Import-Recipe {
    <#
    .SYNOPSIS
    Saves the fields returned by ConvertFrom-RecipeJson as a new recipe.

    .DESCRIPTION
    Saves the recipe and optionally imports its image. Image failures emit a
    warning without deleting the saved recipe.

    .PARAMETER Recipe
    Dictionary of normalized recipe fields, such as the output of
    ConvertFrom-RecipeJson.

    .EXAMPLE
    $recipe = @{ Title = 'Soup'; Ingredients = '1 cup water'; Instructions = 'Simmer' }
    $params = @{ Recipe = $recipe }
    Import-Recipe @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$Recipe
    )

    $recipeId = $null
    try {
        $parameters = @{ Title = $Recipe.Title; Description = $Recipe.Description; Source = $Recipe.Source; PrepTimeMin = $Recipe.PrepTimeMin; CookTimeMin = $Recipe.CookTimeMin; Servings = $Recipe.Servings }
        $recipeId = Save-Recipe @parameters -ErrorAction Stop
        Set-RecipeIngredientsFromText -RecipeId $recipeId -Text $Recipe.Ingredients -ErrorAction Stop
        Set-RecipeStepsFromText -RecipeId $recipeId -Text $Recipe.Instructions -ErrorAction Stop
        Set-RecipeTagFromText -RecipeId $recipeId -Text $Recipe.Tags -ErrorAction Stop
    }
    catch {
        if ($recipeId) {
            try { Remove-Recipe -RecipeId $recipeId -ErrorAction Stop } catch { Write-Warning "Could not remove incomplete recipe $($recipeId): $($_.Exception.Message)" }
        }
        throw
    }

    if (-not [string]::IsNullOrWhiteSpace([string]$Recipe.ImageUrl)) {
        try {
            $image = Get-RecipeImportImage -Url $Recipe.ImageUrl -ErrorAction Stop
            $imageParams = @{ RecipeId = $recipeId; Bytes = $image.Bytes; OriginalFileName = $image.FileName; ErrorAction = 'Stop' }
            Set-RecipeImage @imageParams | Out-Null
        }
        catch {
            Write-Warning "Recipe saved, but its image could not be imported: $($_.Exception.Message)"
        }
    }

    return $recipeId
}