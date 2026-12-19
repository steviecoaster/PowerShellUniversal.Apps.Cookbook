function Get-RecipeImageUrl {
    <#
    .SYNOPSIS
    Builds the endpoint URL for a recipe image.

    .DESCRIPTION
    Returns an image URL with an update-time cache key when available, or null
    when no image is recorded.

    .PARAMETER RecipeId
    Identifier of the recipe whose image URL to build.

    .EXAMPLE
    $params = @{ RecipeId = 42 }
    Get-RecipeImageUrl @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId
    )

    $info = Get-RecipeImageInfo -RecipeId $RecipeId
    if (-not $info) { return $null }

    # Cache bust based on ImageUpdatedAt ticks
    if ($info.UpdatedAt) {
        $ticks = [DateTime]::Parse($info.UpdatedAt).Ticks
        return "/recipe-image/$RecipeId?v=$ticks"
    }

    "/recipe-image/$RecipeId"
}