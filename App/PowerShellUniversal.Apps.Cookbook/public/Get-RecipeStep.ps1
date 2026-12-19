function Get-RecipeStep {
    <#
    .SYNOPSIS
    Gets the directions for a recipe.

    .DESCRIPTION
    Returns step records in their saved order.

    .PARAMETER RecipeId
    Identifier of the recipe whose steps to retrieve.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeStep @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    Invoke-RecipeDbQuery -Query "SELECT * FROM Steps WHERE RecipeId = $RecipeId ORDER BY SortOrder;"
}
