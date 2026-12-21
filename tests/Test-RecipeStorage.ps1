<#
.SYNOPSIS
Tests cookbook recipe storage and image responses.

.DESCRIPTION
Uses a temporary database to check ingredient, direction, and tag writes,
rollback behavior, and image responses. Requires PowerShell 7 and sqlite3; run
in a fresh PowerShell process.

.EXAMPLE
.\tests\Test-RecipeStorage.ps1
#>
$ErrorActionPreference = 'Stop'
if (-not ($IsWindows -or $IsLinux)) { throw 'This isolated database test supports Windows and Linux.' }

$originalData = if ($IsWindows) { $env:ProgramData } else { $env:HOME }
$tempData = Join-Path ([System.IO.Path]::GetTempPath()) ('cookbook-storage-test-' + [guid]::NewGuid().ToString())
try {
    if ($IsWindows) { $env:ProgramData = $tempData } else { $env:HOME = $tempData }
    $module = Join-Path $PSScriptRoot '..' 'App' 'PowerShellUniversal.Apps.Cookbook' 'PowerShellUniversal.Apps.Cookbook.psd1'
    $moduleInstance = Import-Module $module -PassThru -ErrorAction Stop

    $recipeId = Save-Recipe -Title 'Storage test'
    Set-RecipeIngredientsFromText -RecipeId $recipeId -Text "1 cup flour`n2 chef's apples"
    Set-RecipeStepsFromText -RecipeId $recipeId -Text "Stir gently`nUse chef's pan"
    Set-RecipeTagFromText -RecipeId $recipeId -Text "Dinner, Chef's Choice, Dinner"

    $ingredients = @(Invoke-RecipeDbQuery -Query "SELECT Item, SortOrder FROM Ingredients WHERE RecipeId=$recipeId ORDER BY SortOrder;")
    $steps = @(Invoke-RecipeDbQuery -Query "SELECT Instruction, SortOrder FROM Steps WHERE RecipeId=$recipeId ORDER BY SortOrder;")
    $tags = @(Get-RecipeTag -RecipeId $recipeId | ForEach-Object Name)
    if ($ingredients.Count -ne 2 -or $ingredients[0].Item -ne 'flour' -or $ingredients[1].Item -ne "chef's apples") { throw 'Ingredient order or quoting failed.' }
    if ($steps.Count -ne 2 -or $steps[0].Instruction -ne 'Stir gently' -or $steps[1].Instruction -ne "Use chef's pan") { throw 'Direction order or quoting failed.' }
    if ($tags.Count -ne 2 -or $tags -notcontains 'Dinner' -or $tags -notcontains "Chef's Choice") { throw 'Tag quoting or duplicate handling failed.' }

    foreach ($case in @(
        @{ Table = 'Ingredients'; Command = 'Set-RecipeIngredientsFromText'; Text = '1 cup milk' },
        @{ Table = 'Steps'; Command = 'Set-RecipeStepsFromText'; Text = 'New direction' },
        @{ Table = 'RecipeTags'; Command = 'Set-RecipeTagFromText'; Text = 'New tag' }
    )) {
        $table = $case.Table
        Invoke-RecipeDbQuery -Query "CREATE TRIGGER FailInsert BEFORE INSERT ON $table BEGIN SELECT RAISE(FAIL, 'test failure'); END;" | Out-Null
        $failed = $false
        try {
            $params = @{ RecipeId = $recipeId; Text = $case.Text; ErrorAction = 'Stop' }
            & $case.Command @params
        }
        catch { $failed = $true }
        $count = @(Invoke-RecipeDbQuery -Query "SELECT COUNT(*) AS Count FROM $table WHERE RecipeId=$recipeId;")[0].Count
        if (-not $failed -or $count -ne 2) { throw "Failed replacement was not rolled back for $table." }
        Invoke-RecipeDbQuery -Query 'DROP TRIGGER FailInsert;' | Out-Null

        $params = @{ RecipeId = $recipeId; Text = '' }
        & $case.Command @params
        $count = @(Invoke-RecipeDbQuery -Query "SELECT COUNT(*) AS Count FROM $table WHERE RecipeId=$recipeId;")[0].Count
        if ($count -ne 0) { throw "Clearing $table failed." }
    }

    $imageParams = @{ RecipeId = $recipeId; Bytes = [byte[]](0xff, 0xd8, 0xff, 1, 2, 3); OriginalFileName = 'test.jpg' }
    Set-RecipeImage @imageParams | Out-Null
    $imageResponse = & $moduleInstance {
        param([Parameter()][int]$Id)
        function New-PSUApiResponse {
            param([Parameter()][int]$StatusCode, [Parameter()][string]$Body, [Parameter()][string]$ContentType, [Parameter()][byte[]]$Data)
            [pscustomobject]@{ StatusCode = $StatusCode; ContentType = $ContentType; Data = $Data }
        }
        Get-RecipeImageResponse -Id $Id
    } $recipeId
    if ($imageResponse.ContentType -ne 'image/jpeg' -or $imageResponse.Data.Length -ne 6) { throw 'Image response did not use the configured image directory.' }

    'Recipe storage tests passed.'
}
finally {
    Remove-Module PowerShellUniversal.Apps.Cookbook -ErrorAction SilentlyContinue
    if ($IsWindows) { $env:ProgramData = $originalData } else { $env:HOME = $originalData }
    if (Test-Path -LiteralPath $tempData) { Remove-Item -LiteralPath $tempData -Recurse -Force }
}