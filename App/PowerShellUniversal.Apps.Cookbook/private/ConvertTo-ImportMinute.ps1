function ConvertTo-ImportMinute {
    <#
    .SYNOPSIS
    Converts an imported recipe duration to minutes.

    .DESCRIPTION
    Accepts whole minutes or an ISO 8601 duration and rounds partial minutes up.
    Null or empty input returns zero; invalid durations throw an error.

    .PARAMETER Value
    Whole minutes or an ISO 8601 duration, such as PT30M.

    .EXAMPLE
    $params = @{ Value = 'PT1H30M' }
    ConvertTo-ImportMinute @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [object]$Value
    )

    if ($null -eq $Value -or "$Value" -eq '') { return 0 }
    if ("$Value" -match '^\d+$') { return [int]$Value }
    try { return [int][Math]::Ceiling([System.Xml.XmlConvert]::ToTimeSpan([string]$Value).TotalMinutes) }
    catch { throw "Invalid recipe duration: $Value" }
}