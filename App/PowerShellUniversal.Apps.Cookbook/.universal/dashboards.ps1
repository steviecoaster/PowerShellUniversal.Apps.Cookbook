<#
.SYNOPSIS
Registers the cookbook app with PowerShell Universal.

.DESCRIPTION
Defines the Recipe Manager app at /cookbook using the installed cookbook module.
PowerShell Universal loads this configuration from the module's .universal folder.
#>
$app = @{
    Name = 'Recipe Manager'
    BaseUrl = '/cookbook'
    FavIcon = '/cookbook-assets/icon-192.png'
    Module = 'PowerShellUniversal.Apps.Cookbook'
    Command = 'New-UDCookbookApp'
    AutoDeploy = $true
    Description = 'A simple recipe manager and browsing dashboard for PowerShell Universal'
    Environment = 'PowerShell 7'
}

New-PSUApp @app