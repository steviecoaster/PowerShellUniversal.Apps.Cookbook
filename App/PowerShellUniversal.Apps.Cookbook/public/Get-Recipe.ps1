function Get-Recipe {
    <#
    .SYNOPSIS
    Gets recipes matching the supplied filters.

    .DESCRIPTION
    Searches titles and descriptions and can restrict results by tag or favorite
    status. Results include their associated tag names.

    .PARAMETER Search
    Text to match against recipe titles and descriptions.

    .PARAMETER Tag
    Tag name used to restrict the results.

    .PARAMETER FavoriteOnly
    Returns only recipes marked as favorites.

    .EXAMPLE
    $params = @{ Search = 'pasta'; FavoriteOnly = $true }
    Get-Recipe @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Search = "",

        [Parameter()]
        [string]$Tag = "",

        [Parameter()]
        [switch]$FavoriteOnly
    )

    $safeSearch = ($Search ?? "").Replace("'", "''")
    $safeTag    = ($Tag ?? "").Replace("'", "''")

    $favClause = if ($FavoriteOnly) { "AND r.IsFavorite = 1" } else { "" }

    $query = @"
SELECT
    r.RecipeId,
    r.Title,
    r.Description,
    r.PrepTimeMin,
    r.CookTimeMin,
    r.Servings,
    r.IsFavorite,
    r.UpdatedAt,
    COALESCE(GROUP_CONCAT(t.Name, ', '), '') AS Tags
FROM Recipes r
LEFT JOIN RecipeTags rt ON rt.RecipeId = r.RecipeId
LEFT JOIN Tags t ON t.TagId = rt.TagId
WHERE
    (r.Title LIKE '%$safeSearch%' OR r.Description LIKE '%$safeSearch%')
    $favClause
    AND (
        '$safeTag' = ''
        OR EXISTS (
            SELECT 1
            FROM RecipeTags rt2
            JOIN Tags t2 ON t2.TagId = rt2.TagId
            WHERE rt2.RecipeId = r.RecipeId
              AND t2.Name = '$safeTag'
        )
    )
GROUP BY r.RecipeId
ORDER BY r.IsFavorite DESC, r.UpdatedAt DESC;
"@

    Invoke-RecipeDbQuery -Query $query
}