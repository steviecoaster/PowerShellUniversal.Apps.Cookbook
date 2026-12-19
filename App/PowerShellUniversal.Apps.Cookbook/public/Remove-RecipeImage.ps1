function Remove-RecipeImage {
    <#
    .SYNOPSIS
    Removes the image associated with a recipe.

    .DESCRIPTION
    Deletes the image file when present and clears the image metadata. Returns
    false when no image is recorded and true after clearing an image.

    .PARAMETER RecipeId
    Identifier of the recipe whose image to remove.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Remove-RecipeImage @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    $recipe = Get-RecipeById -RecipeId $RecipeId
    if (-not $recipe -or -not $recipe.ImageFileName) {
        return $false
    }

    $path = Get-RecipeImageFilePath -RecipeId $RecipeId -FileName $recipe.ImageFileName
    if (Test-Path $path) {
        Remove-Item -Path $path -Force -ErrorAction SilentlyContinue
    }

    Invoke-RecipeDbQuery -Query @"
UPDATE Recipes
SET ImageFileName = NULL,
    ImageUpdatedAt = NULL,
    UpdatedAt = datetime('now')
WHERE RecipeId = $RecipeId;
"@ | Out-Null

    $true
}
