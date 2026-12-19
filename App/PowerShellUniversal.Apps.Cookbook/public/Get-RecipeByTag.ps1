function Get-RecipeByTag {
    <#
    .SYNOPSIS
    Gets recipes associated with a tag.

    .DESCRIPTION
    Returns matching recipes ordered by their last update time.

    .PARAMETER TagName
    Name of the tag to match.

    .PARAMETER Limit
    Maximum number of recipes to return. The default is 200.

    .EXAMPLE
    $params = @{ TagName = 'dinner'; Limit = 20 }
    Get-RecipeByTag @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$TagName,

        [Parameter()]
        [int]$Limit = 200
    )

    $tagSafe = ConvertTo-SqlSafe $TagName

    Invoke-RecipeDbQuery -Query @"
SELECT r.RecipeId, r.Title, r.Description, r.PrepTimeMin, r.CookTimeMin, r.Servings, r.IsFavorite, r.UpdatedAt
FROM Recipes r
JOIN RecipeTags rt ON rt.RecipeId = r.RecipeId
JOIN Tags t ON t.TagId = rt.TagId
WHERE t.Name = '$tagSafe'
ORDER BY r.UpdatedAt DESC
LIMIT $Limit;
"@
}
