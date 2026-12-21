function Initialize-CookbookPwa {
    <#
    .SYNOPSIS
    Initializes the cookbook's installable-app assets.

    .DESCRIPTION
    Copies the packaged manifest, registration script, and icons into a pwa
    directory beside the database. Updates changed assets and returns the
    destination directory.

    .PARAMETER DatabasePath
    Path to the cookbook database whose parent will contain the pwa directory.

    .PARAMETER AssetPath
    Directory containing the packaged PWA assets.

    .EXAMPLE
    $params = @{ DatabasePath = './data/recipes.db'; AssetPath = './assets/pwa' }
    Initialize-CookbookPwa @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$DatabasePath,

        [Parameter(Mandatory)]
        [string]$AssetPath
    )

    $files = @('manifest.webmanifest', 'register-pwa.js', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png')
    foreach ($file in $files) {
        if (-not (Test-Path -LiteralPath (Join-Path $AssetPath $file) -PathType Leaf)) {
            throw "PWA asset not found: $file"
        }
    }

    $destination = Join-Path (Split-Path -Parent $DatabasePath) 'pwa'
    if (-not (Test-Path -LiteralPath $destination -PathType Container)) {
        New-Item -Path $destination -ItemType Directory -Force | Out-Null
    }
    foreach ($file in $files) {
        $source = Join-Path $AssetPath $file
        $target = Join-Path $destination $file
        if ((Test-Path -LiteralPath $target -PathType Leaf) -and
            (Get-FileHash -LiteralPath $source).Hash -eq (Get-FileHash -LiteralPath $target).Hash) {
            continue
        }
        $temporary = Join-Path $destination ('.{0}.{1}.tmp' -f $file, [guid]::NewGuid().ToString('N'))
        try {
            [System.IO.File]::Copy($source, $temporary)
            [System.IO.File]::Move($temporary, $target, $true)
        }
        finally {
            if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
        }
    }
    return $destination
}