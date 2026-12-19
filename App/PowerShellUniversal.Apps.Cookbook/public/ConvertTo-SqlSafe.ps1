function ConvertTo-SqlSafe {
    <#
    .SYNOPSIS
    Escapes apostrophes for a SQL string literal.

    .DESCRIPTION
    Doubles apostrophes in the supplied text. This does not parameterize a query.

    .PARAMETER Value
    Text to escape. Null is treated as an empty string.

    .EXAMPLE
    $params = @{ Value = "Chef's recipe" }
    ConvertTo-SqlSafe @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [string]$Value
    )

    ($Value ?? "").Replace("'", "''")
}
