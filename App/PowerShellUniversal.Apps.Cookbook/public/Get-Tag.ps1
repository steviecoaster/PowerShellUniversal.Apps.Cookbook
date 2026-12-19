function Get-Tag {
    <#
    .SYNOPSIS
    Gets tags used by recipes.

    .DESCRIPTION
    Returns tags with recipe counts, ordered by count and then name.

    .PARAMETER Limit
    Maximum number of tags to return. The default is 50.

    .EXAMPLE
    $params = @{ Limit = 20 }
    Get-Tag @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [int]$Limit = 50
    )

    Invoke-RecipeDbQuery -Query @"
SELECT
    t.TagId,
    t.Name,
    COUNT(rt.RecipeId) AS RecipeCount
FROM Tags t
LEFT JOIN RecipeTags rt ON rt.TagId = t.TagId
GROUP BY t.TagId, t.Name
HAVING RecipeCount > 0
ORDER BY RecipeCount DESC, t.Name ASC
LIMIT $Limit;
"@
}
