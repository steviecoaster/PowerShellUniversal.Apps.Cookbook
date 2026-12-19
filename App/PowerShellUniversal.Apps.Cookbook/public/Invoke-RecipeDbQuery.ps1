function Invoke-RecipeDbQuery {
    <#
    .SYNOPSIS
    Runs SQL against the configured recipe database.

    .DESCRIPTION
    Ensures the database file exists and passes the query to the SQLite wrapper.

    .PARAMETER Query
    SQL text to execute.

    .EXAMPLE
    $params = @{ Query = 'SELECT RecipeId, Title FROM Recipes;' }
    Invoke-RecipeDbQuery @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Query
    )

    $dbPath = Get-RecipeDatabasePath

    if (-not (Test-Path $dbPath)) {
        # Create DB file if missing (SQLite will also create, but your wrapper checks Test-Path)
        $dbFolder = Split-Path $dbPath -Parent
        if ($dbFolder -and -not (Test-Path $dbFolder)) {
            New-Item -Path $dbFolder -ItemType Directory -Force | Out-Null
        }

        New-Item -Path $dbPath -ItemType File -Force | Out-Null
    }

    Invoke-UniversalSQLiteQuery -Path $dbPath -Query $Query
}
