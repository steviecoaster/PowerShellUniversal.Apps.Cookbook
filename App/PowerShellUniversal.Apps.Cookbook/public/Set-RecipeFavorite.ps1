function Set-RecipeFavorite {
    <#
    .SYNOPSIS
    Sets a recipe's favorite status.

    .DESCRIPTION
    Updates the favorite flag and last-updated time for the recipe.

    .PARAMETER RecipeId
    Identifier of the recipe to update.

    .PARAMETER IsFavorite
    Whether the recipe should be marked as a favorite.

    .EXAMPLE
    $params = @{ RecipeId = 42; IsFavorite = $true }
    Set-RecipeFavorite @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId,

        [Parameter(Mandatory)]
        [bool]$IsFavorite
    )

    $fav = if ($IsFavorite) { 1 } else { 0 }

    Invoke-RecipeDbQuery -Query @"
UPDATE Recipes
SET IsFavorite = $fav,
    UpdatedAt = datetime('now')
WHERE RecipeId = $RecipeId;
"@ | Out-Null
}