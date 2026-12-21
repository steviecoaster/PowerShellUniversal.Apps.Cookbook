<#
.SYNOPSIS
Checks cookbook PowerShell help and repository conventions.

.DESCRIPTION
Parses the app, endpoint, and test scripts without executing them. Checks
comment-based help, parameter attributes, argument spacing, splatted help
examples, function file names, and module manifest exports. Run in a fresh
PowerShell process.

.EXAMPLE
.\tests\Test-PowerShellConventions.ps1
#>
$ErrorActionPreference = 'Stop'
$repository = Split-Path -Parent $PSScriptRoot
$moduleRoot = Join-Path $repository 'App' 'PowerShellUniversal.Apps.Cookbook'
$functionDirectories = @(
    (Resolve-Path (Join-Path $moduleRoot 'public')).Path
    (Resolve-Path (Join-Path $moduleRoot 'private')).Path
)
$files = @(
    Get-ChildItem (Join-Path $repository 'App'), $PSScriptRoot -Recurse -Force -File |
        Where-Object Extension -in '.ps1', '.psm1'
    Get-ChildItem $repository -Filter '*.ps1' -File
)
$issues = [System.Collections.Generic.List[string]]::new()

foreach ($file in $files) {
    $parseErrors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$null, [ref]$parseErrors)
    if ($parseErrors) {
        $issues.Add("$($file.FullName): PowerShell parsing failed.")
        continue
    }

    $helpItems = @()
    if ($file.DirectoryName -in $functionDirectories) {
        $functions = @($ast.FindAll({
            param([Parameter()][object]$Node)
            $Node -is [System.Management.Automation.Language.FunctionDefinitionAst]
        }, $false))
        if ($functions.Count -ne 1 -or $functions[0].Name -ne $file.BaseName) {
            $issues.Add("$($file.FullName): expected one function matching the file name.")
        }
        else {
            $function = $functions[0]
            $help = $function.GetHelpContent()
            if (-not $help -or -not $help.Synopsis -or -not $help.Description -or -not $help.Examples) {
                $issues.Add("$($file.FullName): function help requires a synopsis, description, and example.")
            }
            foreach ($parameter in @($function.Body.ParamBlock.Parameters)) {
                $name = $parameter.Name.VariablePath.UserPath.ToUpperInvariant()
                if (-not $help -or -not $help.Parameters.ContainsKey($name) -or [string]::IsNullOrWhiteSpace($help.Parameters[$name])) {
                    $issues.Add("$($file.FullName): missing help for parameter $name.")
                }
            }
            if ($help) { $helpItems += $help }
        }
    }
    else {
        $help = $ast.GetHelpContent()
        if (-not $help -or -not $help.Synopsis -or -not $help.Description) {
            $issues.Add("$($file.FullName): script help requires a synopsis and description.")
        }
        if ($help) { $helpItems += $help }
    }

    foreach ($parameter in $ast.FindAll({
        param([Parameter()][object]$Node)
        $Node -is [System.Management.Automation.Language.ParameterAst]
    }, $true)) {
        $attributes = @($parameter.Attributes | Where-Object {
            $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -in @('Parameter', 'ParameterAttribute')
        })
        if ($attributes.Count -eq 0) {
            $issues.Add("$($file.FullName):$($parameter.Extent.StartLineNumber) parameter $($parameter.Name.VariablePath.UserPath) lacks [Parameter()].")
        }
    }

    $content = [System.IO.File]::ReadAllText($file.FullName)
    foreach ($command in $ast.FindAll({
        param([Parameter()][object]$Node)
        $Node -is [System.Management.Automation.Language.CommandAst]
    }, $true)) {
        $elements = @($command.CommandElements)
        for ($index = 1; $index -lt $elements.Count; $index++) {
            if ($elements[$index] -isnot [System.Management.Automation.Language.CommandParameterAst]) { continue }
            $value = $null
            $nextIndex = $index + 1
            if ($elements[$index].Argument) {
                $value = $elements[$index]
            }
            elseif ($nextIndex -lt $elements.Count -and $elements[$nextIndex] -isnot [System.Management.Automation.Language.CommandParameterAst]) {
                $value = $elements[$nextIndex]
                $nextIndex++
            }
            if (-not $value -or $nextIndex -ge $elements.Count -or $elements[$nextIndex] -isnot [System.Management.Automation.Language.CommandParameterAst]) { continue }
            $nextParameter = $elements[$nextIndex]
            if ($value.Extent.EndLineNumber -ne $nextParameter.Extent.StartLineNumber) { continue }
            $gap = $content.Substring($value.Extent.EndOffset, $nextParameter.Extent.StartOffset - $value.Extent.EndOffset)
            if ($gap -ne ' ') { $issues.Add("$($file.FullName):$($nextParameter.Extent.StartLineNumber) parameters must be separated by one space.") }
        }
    }

    foreach ($help in $helpItems) {
        foreach ($example in @($help.Examples)) {
            if ($example -match '`\s*\r?\n') { $issues.Add("$($file.FullName): example uses a backtick continuation.") }
            $exampleErrors = $null
            $exampleAst = [System.Management.Automation.Language.Parser]::ParseInput([string]$example, [ref]$null, [ref]$exampleErrors)
            if ($exampleErrors) {
                $issues.Add("$($file.FullName): help example does not parse.")
                continue
            }
            foreach ($command in $exampleAst.FindAll({
                param([Parameter()][object]$Node)
                $Node -is [System.Management.Automation.Language.CommandAst]
            }, $true)) {
                if (@($command.CommandElements | Where-Object { $_ -is [System.Management.Automation.Language.CommandParameterAst] }).Count -gt 0) {
                    $issues.Add("$($file.FullName): help example uses non-splatted parameters.")
                }
            }
        }
    }
}

$manifest = Import-PowerShellDataFile (Join-Path $moduleRoot 'PowerShellUniversal.Apps.Cookbook.psd1')
if (-not $manifest.PowerShellVersion -or [version]$manifest.PowerShellVersion -lt [version]'7.0') {
    $issues.Add('Manifest must declare the documented PowerShell 7 minimum.')
}
$publicFunctions = @(Get-ChildItem (Join-Path $moduleRoot 'public') -Filter '*.ps1' -File | ForEach-Object BaseName)
foreach ($name in $manifest.FunctionsToExport) {
    if ($name -notin $publicFunctions) { $issues.Add("Manifest exports nonexistent function $name.") }
}
foreach ($name in $publicFunctions) {
    if ($name -notin $manifest.FunctionsToExport) { $issues.Add("Public function $name is not exported.") }
}
if (@($manifest.FunctionsToExport | Sort-Object -Unique).Count -ne @($manifest.FunctionsToExport).Count) {
    $issues.Add('Manifest contains duplicate function exports.')
}
if ($manifest.CmdletsToExport -contains '*' -or $manifest.AliasesToExport -contains '*') {
    $issues.Add('Manifest cmdlet and alias exports must not use wildcards.')
}

if ($issues.Count) { throw ($issues -join [Environment]::NewLine) }
'PowerShell help and conventions checks passed.'