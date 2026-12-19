function Get-RecipeImageInfo {
    <#
    .SYNOPSIS
    Gets metadata for a recipe image.

    .DESCRIPTION
    Returns the stored file name, update time, and extension, or null when no
    image is recorded for the recipe.

    .PARAMETER RecipeId
    Identifier of the recipe whose image metadata to retrieve.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeImageInfo @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    $row = Invoke-RecipeDbQuery -Query @"
SELECT ImageFileName, ImageUpdatedAt
FROM Recipes
WHERE RecipeId = $RecipeId;
"@

    if (-not $row -or -not $row.ImageFileName) {
        return $null
    }

    $fileName = $row.ImageFileName
    $updated  = $row.ImageUpdatedAt

    [pscustomobject]@{
        FileName   = $fileName
        UpdatedAt  = $updated
        Extension  = [System.IO.Path]::GetExtension($fileName)
    }
}