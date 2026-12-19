function Get-RecipeById {
    <#
    .SYNOPSIS
    Gets a recipe by its identifier.

    .DESCRIPTION
    Queries the recipe record associated with the supplied identifier.

    .PARAMETER RecipeId
    Identifier of the recipe to retrieve.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeById @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    Invoke-RecipeDbQuery -Query "SELECT * FROM Recipes WHERE RecipeId = $RecipeId;"
}
