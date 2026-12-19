function Get-RecipeDatabasePath {
    <#
    .SYNOPSIS
    Gets the initialized recipe database path.

    .DESCRIPTION
    Returns the module's database path or throws if it has not been initialized.

    .EXAMPLE
    Get-RecipeDatabasePath
    #>
    [CmdletBinding()]
    param()

    if (-not $Script:RecipeDbPath) {
        throw "Recipe database path not initialized. `$Script:RecipeDbPath is not set. Check module initialization (.psm1)."
    }

    $Script:RecipeDbPath
}
