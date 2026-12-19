function ConvertFrom-StepText {
    <#
    .SYNOPSIS
    Converts direction text into individual steps.

    .DESCRIPTION
    Trims each line and returns the nonempty steps in their original order.

    .PARAMETER Text
    Direction text containing one step per line.

    .EXAMPLE
    $params = @{ Text = "Mix ingredients`nBake until golden" }
    ConvertFrom-StepText @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string]$Text
    )

    ($Text -split "`n" | ForEach-Object { $_.Trim() }) | Where-Object { $_ }
}
