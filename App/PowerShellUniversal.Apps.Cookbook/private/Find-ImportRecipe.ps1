function Find-ImportRecipe {
    <#
    .SYNOPSIS
    Finds the first Schema.org Recipe object in structured data.

    .DESCRIPTION
    Searches arrays and supported graph, main entity, and list item properties
    for a dictionary whose type identifies a Recipe. Returns no value when
    no recipe is found.

    .PARAMETER Value
    Structured data to search, represented as dictionaries and arrays.

    .EXAMPLE
    $params = @{ Value = @{ '@type' = 'Recipe'; name = 'Soup' } }
    Find-ImportRecipe @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [object]$Value
    )

    if ($null -eq $Value) { return }
    if ($Value -is [array]) {
        foreach ($item in $Value) {
            $found = Find-ImportRecipe -Value $item
            if ($found) { return $found }
        }
        return
    }
    if ($Value -isnot [System.Collections.IDictionary]) { return }

    if (@($Value['@type'] | Where-Object { $_ -in @('Recipe', 'https://schema.org/Recipe', 'http://schema.org/Recipe') }).Count -gt 0) {
        return $Value
    }
    foreach ($key in @('@graph', 'mainEntity', 'itemListElement', 'item')) {
        if ($Value.Contains($key)) {
            $found = Find-ImportRecipe -Value $Value[$key]
            if ($found) { return $found }
        }
    }
}