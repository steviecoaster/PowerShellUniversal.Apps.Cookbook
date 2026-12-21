<#
.SYNOPSIS
Registers the cookbook image endpoints.

.DESCRIPTION
Maps recipe-image requests to the module.
PowerShell Universal loads this configuration from the module's .universal folder.
#>
New-PSUEndpoint -Url "/recipe-image/:id" -Method Get -Module 'PowerShellUniversal.Apps.Cookbook' -Command 'Get-RecipeImageResponse'