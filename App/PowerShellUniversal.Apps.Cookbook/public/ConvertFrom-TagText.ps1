function ConvertFrom-TagText {
    <#
    .SYNOPSIS
    Converts comma-separated text into tags.

    .DESCRIPTION
    Trims tag names, removes empty entries, and returns unique values.

    .PARAMETER Text
    Comma-separated tag names.

    .EXAMPLE
    $params = @{ Text = 'dinner, pasta' }
    ConvertFrom-TagText @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Text
    )

    ($Text -split "," | ForEach-Object { $_.Trim() }) | Where-Object { $_ } | Select-Object -Unique
}
