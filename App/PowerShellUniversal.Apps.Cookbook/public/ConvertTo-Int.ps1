function ConvertTo-Int {
    <#
    .SYNOPSIS
    Converts a value to an integer with a fallback.

    .DESCRIPTION
    Returns the default when the value is null, empty, or cannot be converted.

    .PARAMETER Value
    Value to convert to an integer.

    .PARAMETER Default
    Integer returned when conversion fails. The default is zero.

    .EXAMPLE
    $params = @{ Value = '15'; Default = 0 }
    ConvertTo-Int @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [AllowNull()]
        $Value,

        [Parameter()]
        [int]$Default = 0
    )

    try {
        if ($null -eq $Value -or $Value -eq "") { return $Default }
        [int]$Value
    }
    catch { $Default }
}
