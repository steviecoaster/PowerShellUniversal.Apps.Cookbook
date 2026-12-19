function Get-RecipeImagePath {
    <#
    .SYNOPSIS
    Gets the path to an existing recipe image.

    .DESCRIPTION
    Returns the stored image path when the recipe and file exist; otherwise,
    returns null.

    .PARAMETER RecipeId
    Identifier of the recipe whose image path to retrieve.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeImagePath @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    # Assumes your recipe record has ImageFileName
    $recipe = Get-RecipeById -RecipeId $RecipeId
    if (-not $recipe -or -not $recipe.ImageFileName) {
        return $null
    }

    $path = Get-RecipeImageFilePath -RecipeId $RecipeId -FileName $recipe.ImageFileName
    if (-not (Test-Path $path)) {
        return $null
    }

    $path
}
