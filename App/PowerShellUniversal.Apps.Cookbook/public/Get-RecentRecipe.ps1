function Get-RecentRecipe {
    <#
    .SYNOPSIS
    Gets recently updated recipes.

    .DESCRIPTION
    Returns recipes ordered by their last update time.

    .PARAMETER Limit
    Maximum number of recipes to return. The default is six.

    .EXAMPLE
    $params = @{ Limit = 5 }
    Get-RecentRecipe @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [int]$Limit = 6
    )

    Invoke-RecipeDbQuery -Query @"
SELECT RecipeId, Title, PrepTimeMin, CookTimeMin, Servings, UpdatedAt, IsFavorite
FROM Recipes
ORDER BY UpdatedAt DESC
LIMIT $Limit;
"@
}