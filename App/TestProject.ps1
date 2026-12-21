<#
.SYNOPSIS
Copies the cookbook module into a local PowerShell Universal repository.

.DESCRIPTION
Stops the PowerShell Universal Windows service, copies the module to its
repository, and starts the service again. Review the paths and use only with
an appropriate development instance.

.EXAMPLE
.\App\TestProject.ps1

.NOTES
This script interrupts the local PowerShell Universal service and requires
permission to stop and start it and write to the repository.
#>
Stop-Service PowerShellUniversal

$PSURoot = 'C:\ProgramData\UniversalAutomation\Repository\Modules'
$app = Join-Path $PSScriptRoot -ChildPath 'PowerShellUniversal.Apps.Cookbook'

Copy-Item $app -Recurse -Destination $PSURoot -Force

Start-Service PowerShellUniversal
Clear-Host