function Get-RecipeDbDirectory {
    <#
    .SYNOPSIS
    Gets the directory containing the recipe database.

    .DESCRIPTION
    Returns the parent directory of the module's configured database path.

    .EXAMPLE
    Get-RecipeDbDirectory
    #>
    [CmdletBinding()]
    param()

    Split-Path -Parent $Script:RecipeDbPath
}