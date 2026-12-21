<#
.SYNOPSIS
Publishes the cookbook PWA asset directory.

.DESCRIPTION
Registers only the initialized pwa directory beside the database at
/cookbook-assets. PowerShell Universal loads this configuration from the
module's .universal folder.
#>
if (-not (Get-Module PowerShellUniversal.Apps.Cookbook)) {
    Import-Module PowerShellUniversal.Apps.Cookbook -ErrorAction Stop
}

$cookbookDatabaseDirectory = Split-Path -Parent (Get-RecipeDatabasePath)
$cookbookPwaPath = Join-Path $cookbookDatabaseDirectory 'pwa'
foreach ($cookbookPwaFile in @('manifest.webmanifest', 'register-pwa.js', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png')) {
    if (-not (Test-Path -LiteralPath (Join-Path $cookbookPwaPath $cookbookPwaFile) -PathType Leaf)) {
        throw "Cookbook PWA asset not found: $cookbookPwaFile"
    }
}
$cookbookPwaFolder = @{
    Name = 'Cookbook PWA'
    Path = $cookbookPwaPath
    RequestPath = '/cookbook-assets'
}
New-PSUPublishedFolder @cookbookPwaFolder