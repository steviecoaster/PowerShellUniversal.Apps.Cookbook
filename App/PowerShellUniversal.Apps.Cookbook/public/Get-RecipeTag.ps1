function Get-RecipeTag {
    <#
    .SYNOPSIS
    Gets the tags assigned to a recipe.

    .DESCRIPTION
    Returns matching tag names in alphabetical order.

    .PARAMETER RecipeId
    Identifier of the recipe whose tags to retrieve.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeTag @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    Invoke-RecipeDbQuery -Query @"
SELECT t.Name
FROM Tags t
JOIN RecipeTags rt ON rt.TagId = t.TagId
WHERE rt.RecipeId = $RecipeId
ORDER BY t.Name;
"@
}
