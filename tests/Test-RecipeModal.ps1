<#
.SYNOPSIS
Tests recipe deletion and navigation callbacks.

.DESCRIPTION
Uses mocked PSU controls and storage to check delete confirmation, redirects,
refreshes, and failure handling without modifying a recipe database. Run in a
fresh PowerShell process.

.EXAMPLE
.\tests\Test-RecipeModal.ps1
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..' 'App' 'PowerShellUniversal.Apps.Cookbook' 'public' 'Show-RecipeModal.ps1')

function Get-RecipeById { param([Parameter()][int]$RecipeId) @{} }
function Get-RecipeIngredient { param([Parameter()][int]$RecipeId) }
function Get-RecipeStep { param([Parameter()][int]$RecipeId) }
function Get-RecipeTag { param([Parameter()][int]$RecipeId) }
function ConvertTo-IngredientText { param([Parameter()][object]$Ingredients) '' }
function ConvertTo-StepText { param([Parameter()][object]$Steps) '' }
function ConvertTo-TagText { param([Parameter()][object]$Tags) '' }
function Show-UDModal {
    param([Parameter()][switch]$FullWidth, [Parameter()][switch]$Persistent, [Parameter()][string]$MaxWidth,
        [Parameter()][scriptblock]$Header, [Parameter()][scriptblock]$Content, [Parameter()][scriptblock]$Footer)
    if ($Footer) { & $Footer }
    elseif ($Content) { & $Content }
}
function New-UDElement {
    param([Parameter()][string]$Tag, [Parameter()][hashtable]$Attributes, [Parameter()][scriptblock]$Content)
    if ($Content) { & $Content }
}
function New-UDButton {
    param([Parameter()][string]$Text, [Parameter()][string]$Variant, [Parameter()][string]$ClassName,
        [Parameter()][string]$Color, [Parameter()][scriptblock]$OnClick)
    if ($Text -eq 'Delete Recipe' -or ($Text -eq 'Delete' -and $script:confirmDelete)) { & $OnClick }
}
function New-UDTypography { param([Parameter()][string]$Text, [Parameter()][string]$Variant) }
function Remove-Recipe {
    [CmdletBinding()]
    param([Parameter()][int]$RecipeId)
    if ($script:failDelete) { throw 'Simulated delete failure' }
    $script:events += "delete:$RecipeId"
}
function Hide-UDModal { $script:events += 'hide' }
function Show-UDToast { param([Parameter()][string]$Message, [Parameter()][int]$Duration) $script:events += 'toast' }
function Sync-UDElement {
    [CmdletBinding()]
    param([Parameter()][string]$Id)
    $script:events += "sync:$Id"
}
function Invoke-UDRedirect { param([Parameter()][string]$Url) $script:events += "redirect:$Url" }

$script:confirmDelete = $true
$script:events = @()
$params = @{ RecipeId = 42; SyncId = @('recipeView'); DeleteRedirectUrl = '/browse' }
Show-RecipeModal @params
if (($events -join ',') -ne 'delete:42,hide,toast,hide,redirect:/browse') { throw "Recipe-page delete failed: $events" }

$script:events = @()
$params = @{ RecipeId = 43; SyncId = @('home') }
Show-RecipeModal @params
if (($events -join ',') -ne 'delete:43,hide,toast,hide,sync:home') { throw "Home delete failed: $events" }

$script:events = @()
$params = @{ RecipeId = 44; SyncId = @('recipeCards', 'tagChips') }
Show-RecipeModal @params
if (($events -join ',') -ne 'delete:44,hide,toast,hide,sync:recipeCards,sync:tagChips') { throw "Browse delete failed: $events" }

$script:events = @()
$script:confirmDelete = $false
Show-RecipeModal -RecipeId 45 -DeleteRedirectUrl '/browse'
if ($events.Count -ne 0) { throw 'Delete occurred without confirmation.' }

$script:events = @()
$script:confirmDelete = $true
$script:failDelete = $true
$failed = $false
try { Show-RecipeModal -RecipeId 46 -DeleteRedirectUrl '/browse' } catch { $failed = $true }
if (-not $failed -or $events.Count -ne 0) { throw 'A failed delete triggered navigation or refresh.' }

'Recipe modal deletion tests passed.'