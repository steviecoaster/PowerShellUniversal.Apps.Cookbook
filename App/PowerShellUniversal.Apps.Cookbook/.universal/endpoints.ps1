<#
.SYNOPSIS
Registers the cookbook recipe-image endpoint.

.DESCRIPTION
Maps image requests to the module's Get-RecipeImageResponse command. PowerShell
Universal loads this configuration from the module's .universal folder.
#>
New-PSUEndpoint -Url "/recipe-image/:id" -Method Get -Module 'PowerShellUniversal.Apps.Cookbook' -Command 'Get-RecipeImageResponse'