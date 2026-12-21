function Get-ImportInstruction {
    <#
    .SYNOPSIS
    Extracts ordered directions from Schema.org recipe instructions.

    .DESCRIPTION
    Returns instruction strings and text from instruction objects, including
    directions nested in sections.

    .PARAMETER Value
    Instruction text, objects, or an array of instructions and sections.

    .EXAMPLE
    $params = @{ Value = @(@{ text = 'Mix the ingredients' }) }
    Get-ImportInstruction @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [object]$Value
    )

    foreach ($item in @($Value)) {
        if ($item -is [string]) {
            if ($item.Trim()) { $item.Trim() }
        }
        elseif ($item -is [System.Collections.IDictionary]) {
            if ($item['itemListElement']) { Get-ImportInstruction -Value $item['itemListElement'] }
            elseif ($item['text']) { [string]$item['text'] }
        }
    }
}