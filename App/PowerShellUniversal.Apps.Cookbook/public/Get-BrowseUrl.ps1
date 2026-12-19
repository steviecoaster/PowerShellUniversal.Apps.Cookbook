function Get-BrowseUrl {
    <#
    .SYNOPSIS
    Builds a URL for browsing recipes.

    .DESCRIPTION
    Adds URL-encoded category, search, and favorite filters when supplied.

    .PARAMETER Tag
    Category name to include in the URL.

    .PARAMETER Q
    Search text to include in the URL.

    .PARAMETER Fav
    Whether to restrict the URL to favorites.

    .EXAMPLE
    $params = @{ Tag = 'pasta'; Q = 'quick'; Fav = $true }
    Get-BrowseUrl @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Tag,

        [Parameter()]
        [string]$Q,

        [Parameter()]
        [bool]$Fav
    )

    $parts = @()
    if ($Tag) { $parts += "tag=$([uri]::EscapeDataString($Tag))" }
    if ($Q) { $parts += "q=$([uri]::EscapeDataString($Q))" }
    if ($Fav) { $parts += "fav=1" }

    if ($parts.Count -gt 0) {
        return "/browse?$($parts -join '&')"
    }

    "/browse"
}