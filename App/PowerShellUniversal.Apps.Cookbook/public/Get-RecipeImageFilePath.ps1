function Get-RecipeImageFilePath {
    <#
    .SYNOPSIS
    Builds a path for a recipe image file.

    .DESCRIPTION
    Joins the supplied file name to the configured recipe image directory.

    .PARAMETER RecipeId
    Identifier of the recipe associated with the image. Retained for
    compatibility; the path is built from FileName.

    .PARAMETER FileName
    Name of the image file.

    .EXAMPLE
    $params = @{ RecipeId = 42; FileName = 'Recipe_42.jpg' }
    Get-RecipeImageFilePath @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId,

        [Parameter(Mandatory)]
        [string]$FileName
    )

    if (-not $FileName) {
        throw "Get-RecipeImageFilePath: FileName was null or empty."
    }

    $folder = Get-RecipeImageFolder
    Join-Path $folder $FileName
}
