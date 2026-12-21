<#
.SYNOPSIS
Registers the cookbook image endpoints.

.DESCRIPTION
Maps recipe-image requests to the module and provides a site-wide iOS icon.
PowerShell Universal loads this configuration from the module's .universal folder.
#>
New-PSUEndpoint -Url "/recipe-image/:id" -Method Get -Module 'PowerShellUniversal.Apps.Cookbook' -Command 'Get-RecipeImageResponse'

New-PSUEndpoint -Url '/apple-touch-icon.png' -Method Get -Endpoint {
	Import-Module PowerShellUniversal.Apps.Cookbook -ErrorAction Stop
	$iconPath = Join-Path (Split-Path -Parent (Get-RecipeDatabasePath)) 'pwa' 'apple-touch-icon.png'
	New-PSUApiResponse -ContentType 'image/png' -Data ([System.IO.File]::ReadAllBytes($iconPath))
}