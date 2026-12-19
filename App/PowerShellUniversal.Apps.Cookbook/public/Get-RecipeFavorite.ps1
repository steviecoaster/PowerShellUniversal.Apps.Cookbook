function Get-RecipeFavorite {
    <#
    .SYNOPSIS
    Gets a recipe's favorite status.

    .DESCRIPTION
    Returns true when the recipe is marked as a favorite; otherwise, returns false.

    .PARAMETER RecipeId
    Identifier of the recipe to check.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeFavorite @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    $row = Invoke-RecipeDbQuery -Query "SELECT IsFavorite FROM Recipes WHERE RecipeId = $RecipeId;"
    if (-not $row) { return $false }

    return ([int]$row.IsFavorite -eq 1)
}