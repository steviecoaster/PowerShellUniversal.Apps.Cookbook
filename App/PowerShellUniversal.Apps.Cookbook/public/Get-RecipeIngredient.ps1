function Get-RecipeIngredient {
    <#
    .SYNOPSIS
    Gets the ingredients for a recipe.

    .DESCRIPTION
    Returns ingredient records in their saved order.

    .PARAMETER RecipeId
    Identifier of the recipe whose ingredients to retrieve.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeIngredient @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    Invoke-RecipeDbQuery -Query "SELECT * FROM Ingredients WHERE RecipeId = $RecipeId ORDER BY SortOrder;"
}
