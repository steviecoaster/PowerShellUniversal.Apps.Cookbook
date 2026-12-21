<#
.SYNOPSIS
Tests cookbook PWA asset initialization and PSU registration.

.DESCRIPTION
Uses a temporary data directory and mocked PSU registration to check the
manifest, icons, app wiring, updates, and missing-asset behavior. Requires
PowerShell 7 and sqlite3; run in a fresh PowerShell process.

.EXAMPLE
.\tests\Test-CookbookPwa.ps1
#>
$ErrorActionPreference = 'Stop'
if (-not ($IsWindows -or $IsLinux)) { throw 'This isolated data-directory test supports Windows and Linux.' }

$originalData = if ($IsWindows) { $env:ProgramData } else { $env:HOME }
$originalModulePath = $env:PSModulePath
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('cookbook-pwa-test-' + [guid]::NewGuid().ToString())
$moduleRoot = Join-Path $PSScriptRoot '..' 'App' 'PowerShellUniversal.Apps.Cookbook'
try {
    $dataRoot = Join-Path $tempRoot 'data'
    if ($IsWindows) { $env:ProgramData = $dataRoot } else { $env:HOME = $dataRoot }
    $env:PSModulePath = (Resolve-Path (Join-Path $moduleRoot '..')).Path + [System.IO.Path]::PathSeparator + $originalModulePath
    function New-PSUPublishedFolder {
        param([Parameter()][string]$Name, [Parameter()][string]$Path, [Parameter()][string]$RequestPath)
        [pscustomobject]@{ Name = $Name; Path = $Path; RequestPath = $RequestPath }
    }

    $registration = . (Join-Path $moduleRoot '.universal' 'publishedFolders.ps1')
    $databaseDirectory = Split-Path -Parent (Get-RecipeDatabasePath)
    $destination = Join-Path $databaseDirectory 'pwa'
    if ($registration.Name -ne 'Cookbook PWA' -or $registration.Path -ne $destination -or $registration.RequestPath -ne '/cookbook-assets' -or $registration.Path -eq $databaseDirectory) {
        throw 'Published folder does not point exclusively to the PWA directory.'
    }

    $assetNames = @('manifest.webmanifest', 'register-pwa.js', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png')
    if (@(Get-ChildItem -LiteralPath $destination -File).Count -ne $assetNames.Count) { throw 'Unexpected published assets.' }
    foreach ($asset in $assetNames) {
        $source = Join-Path $moduleRoot 'assets' 'pwa' $asset
        $target = Join-Path $destination $asset
        if (-not (Test-Path -LiteralPath $target -PathType Leaf) -or (Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $target).Hash) {
            throw "PWA asset was not copied correctly: $asset"
        }
    }

    function New-PSUEndpoint {
        param($Url, $Method, $Module, $Command, $Endpoint)
        [pscustomobject]@{ Url = $Url; Method = $Method; Endpoint = $Endpoint }
    }
    function New-PSUApiResponse {
        param($ContentType, $Data)
        [pscustomobject]@{ ContentType = $ContentType; Data = $Data }
    }
    $iconEndpoint = @(. (Join-Path $moduleRoot '.universal' 'endpoints.ps1') | Where-Object { $_.Url -eq '/apple-touch-icon.png' })
    if ($iconEndpoint.Count -ne 1 -or $iconEndpoint[0].Method -ne 'Get') { throw 'The iOS icon endpoint is not registered.' }
    $iconResponse = & $iconEndpoint[0].Endpoint
    $expectedIcon = [System.IO.File]::ReadAllBytes((Join-Path $destination 'apple-touch-icon.png'))
    if ($iconResponse.ContentType -ne 'image/png' -or -not [System.Linq.Enumerable]::SequenceEqual([byte[]]$iconResponse.Data, [byte[]]$expectedIcon)) {
        throw 'The iOS icon endpoint returned the wrong content.'
    }

    $manifestPath = Join-Path $destination 'manifest.webmanifest'
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    function New-PSUApp {
        param($Name, $BaseUrl, $FavIcon, $Module, $Command, $AutoDeploy, $Description, $Environment)
        [pscustomobject]@{ BaseUrl = $BaseUrl; FavIcon = $FavIcon }
    }
    $appRegistration = . (Join-Path $moduleRoot '.universal' 'dashboards.ps1')
    if ($appRegistration.FavIcon -ne '/cookbook-assets/icon-192.png') { throw 'The app favicon is not configured.' }
    function New-UDPage {
        param($Name, $Url, $Content)
        [pscustomobject]@{ Url = $Url }
    }
    . (Join-Path $moduleRoot 'dashboards' 'Cookbook' 'pages' 'home.ps1')
    $homeUrl = $appRegistration.BaseUrl.TrimEnd('/') + $homepage.Url.TrimEnd('/')
    if ($manifest.id -ne '/cookbook/' -or $manifest.start_url -ne $homeUrl -or $manifest.scope -ne $appRegistration.BaseUrl.TrimEnd('/') -or $manifest.display -ne 'standalone') {
        throw 'PWA manifest does not describe the cookbook app.'
    }
    foreach ($size in @(192, 512)) {
        $icon = @($manifest.icons | Where-Object { $_.sizes -eq "${size}x${size}" -and $_.type -eq 'image/png' })
        if ($icon.Count -ne 1 -or $icon[0].src -ne "/cookbook-assets/icon-$size.png") { throw "Manifest icon is missing: $size" }
        $bytes = [System.IO.File]::ReadAllBytes((Join-Path $destination "icon-$size.png"))
        if ($bytes.Length -lt 24 -or [System.BitConverter]::ToString($bytes, 0, 8) -ne '89-50-4E-47-0D-0A-1A-0A') { throw "Invalid PNG icon: $size" }
        $width = ([int]$bytes[16] * 16777216) + ([int]$bytes[17] * 65536) + ([int]$bytes[18] * 256) + [int]$bytes[19]
        $height = ([int]$bytes[20] * 16777216) + ([int]$bytes[21] * 65536) + ([int]$bytes[22] * 256) + [int]$bytes[23]
        if ($width -ne $size -or $height -ne $size) { throw "Incorrect icon dimensions: $size" }
    }

    function New-UDList { param([Parameter()][scriptblock]$Content) @{} }
    function New-UDApp {
        param([Parameter()][string]$Title, [Parameter()][object[]]$Pages, [Parameter()][object]$Navigation,
            [Parameter()][string]$NavigationLayout, [Parameter()][string[]]$Scripts)
        [pscustomobject]@{ Title = $Title; Scripts = $Scripts }
    }
    $app = & (Join-Path $moduleRoot 'dashboards' 'Cookbook' 'Cookbook.ps1')
    if ($app.Scripts -notcontains '/cookbook-assets/register-pwa.js') { throw 'The app does not load the manifest-registration script.' }

    $marker = [datetime]::SpecifyKind([datetime]'2001-01-01', [System.DateTimeKind]::Utc)
    [System.IO.File]::SetLastWriteTimeUtc($manifestPath, $marker)
    Import-Module PowerShellUniversal.Apps.Cookbook -Force -ErrorAction Stop
    if ([System.IO.File]::GetLastWriteTimeUtc($manifestPath) -ne $marker) { throw 'Unchanged PWA assets were rewritten.' }
    [System.IO.File]::WriteAllText($manifestPath, 'old')
    Import-Module PowerShellUniversal.Apps.Cookbook -Force -ErrorAction Stop
    if ((Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json).name -ne 'Kitchen Library') { throw 'Changed PWA assets were not updated.' }
    if (@(Get-ChildItem -LiteralPath $destination -Force -Filter '*.tmp').Count -ne 0) { throw 'Temporary PWA files were left behind.' }

    $brokenModule = Join-Path $tempRoot 'broken-module'
    New-Item -Path $brokenModule -ItemType Directory -Force | Out-Null
    Get-ChildItem -LiteralPath $moduleRoot -Force | Copy-Item -Destination $brokenModule -Recurse -Force
    Remove-Item -LiteralPath (Join-Path $brokenModule 'assets' 'pwa' 'icon-512.png')
    Remove-Module PowerShellUniversal.Apps.Cookbook -ErrorAction Stop
    $brokenData = Join-Path $tempRoot 'broken-data'
    if ($IsWindows) { $env:ProgramData = $brokenData } else { $env:HOME = $brokenData }
    $loadedModule = Import-Module (Join-Path $brokenModule 'PowerShellUniversal.Apps.Cookbook.psd1') -PassThru -ErrorAction Stop
    if (-not $loadedModule -or -not (Get-Command Get-RecipeDatabasePath -ErrorAction SilentlyContinue)) { throw 'Missing PWA assets prevented the cookbook module from loading.' }
    $failed = $false
    try { . (Join-Path $moduleRoot '.universal' 'publishedFolders.ps1') | Out-Null } catch { $failed = $true }
    if (-not $failed) { throw 'An incomplete PWA directory was published.' }

    'Cookbook PWA tests passed.'
}
finally {
    Remove-Module PowerShellUniversal.Apps.Cookbook -ErrorAction SilentlyContinue
    if ($IsWindows) { $env:ProgramData = $originalData } else { $env:HOME = $originalData }
    $env:PSModulePath = $originalModulePath
    if (Test-Path -LiteralPath $tempRoot) { Remove-Item -LiteralPath $tempRoot -Recurse -Force }
}