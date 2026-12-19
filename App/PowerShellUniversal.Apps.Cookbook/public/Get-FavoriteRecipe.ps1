function Get-FavoriteRecipe {
    <#
    .SYNOPSIS
    Gets recently updated favorite recipes.

    .DESCRIPTION
    Returns favorite recipes ordered by their last update time.

    .PARAMETER Limit
    Maximum number of recipes to return. The default is six.

    .EXAMPLE
    $params = @{ Limit = 5 }
    Get-FavoriteRecipe @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [int]$Limit = 6
    )

    Invoke-RecipeDbQuery -Query @"
SELECT RecipeId, Title, PrepTimeMin, CookTimeMin, Servings, UpdatedAt
FROM Recipes
WHERE IsFavorite = 1
ORDER BY UpdatedAt DESC
LIMIT $Limit;
"@
}
