function Initialize-RecipeDbFile {
    <#
    .SYNOPSIS
    Creates a recipe database file when it does not exist.

    .DESCRIPTION
    Creates an empty file at the supplied path if no file is present.

    .PARAMETER DatabaseFile
    Path of the database file to create.

    .EXAMPLE
    $params = @{ DatabaseFile = '.\recipes.db' }
    Initialize-RecipeDbFile @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$DatabaseFile
    )
    
    if (-not (Test-Path $DatabaseFile)) {
        $null = New-Item $DatabaseFile -ItemType File -Force
    }
}