function ConvertTo-TagText {
    <#
    .SYNOPSIS
    Formats tags as comma-separated text.

    .DESCRIPTION
    Joins tag names, or supplied text values, for editing.

    .PARAMETER Tags
    Tag objects with a Name property or text values.

    .EXAMPLE
    $params = @{ Tags = @('dinner', 'pasta') }
    ConvertTo-TagText @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [array]$Tags
    )

    (@($Tags) | ForEach-Object { $_.Name ?? $_ }) -join ", "
}
