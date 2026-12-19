function Invoke-RecipeImageEndpoint {
    <#
    .SYNOPSIS
    Returns a recipe image through a PowerShell Universal API response.

    .DESCRIPTION
    Reads the configured image file and returns its bytes with a content type,
    or a 404 response when its metadata or file is unavailable.

    .PARAMETER Id
    Identifier of the recipe whose image to return.

    .EXAMPLE
    $params = @{ Id = 42 }
    Invoke-RecipeImageEndpoint @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$Id
    )

    $info = Get-RecipeImageInfo -RecipeId $Id

    if (-not $info) {
       New-PSUApiResponse -StatusCode 404 -Body 'Image file missing.'
        return
    }

    $path = Join-Path (Get-RecipeImageFolder) $info.FileName
    if (-not (Test-Path $path)) {
        New-PSUApiResponse -StatusCode 404 -Body 'Image folder missing'
        return
    }

    $ext = ($info.Extension ?? "").ToLower()
    $contentType = switch ($ext) {
        ".png"  { "image/png" }
        ".gif"  { "image/gif" }
        ".webp" { "image/webp" }
        ".bmp"  { "image/bmp" }
        ".jpg"  { "image/jpeg" }
        ".jpeg" { "image/jpeg" }
        default { "application/octet-stream" }
    }

    $bytes = [System.IO.File]::ReadAllBytes($path)

    New-PSUApiResponse -ContentType $contentType -Data $bytes
}
