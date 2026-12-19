function ConvertTo-StepText {
    <#
    .SYNOPSIS
    Formats recipe steps as editable text.

    .DESCRIPTION
    Joins step instructions, or supplied text values, with newlines.

    .PARAMETER Steps
    Step objects with an Instruction property or text values.

    .EXAMPLE
    $params = @{ Steps = @('Mix ingredients', 'Bake until golden') }
    ConvertTo-StepText @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [array]$Steps
    )

    (@($Steps) | ForEach-Object { $_.Instruction ?? $_ }) -join "`n"
}
