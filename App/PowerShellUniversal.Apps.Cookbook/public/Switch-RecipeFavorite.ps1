function Switch-RecipeFavorite {
    <#
    .SYNOPSIS
    Toggles a recipe's favorite status.

    .DESCRIPTION
    Switches the stored favorite flag and updates the recipe's timestamp.

    .PARAMETER RecipeId
    Identifier of the recipe to update.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Switch-RecipeFavorite @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    Invoke-RecipeDbQuery -Query @"
UPDATE Recipes
SET IsFavorite = CASE WHEN IsFavorite = 1 THEN 0 ELSE 1 END,
    UpdatedAt = datetime('now')
WHERE RecipeId = $RecipeId;
"@ | Out-Null
}