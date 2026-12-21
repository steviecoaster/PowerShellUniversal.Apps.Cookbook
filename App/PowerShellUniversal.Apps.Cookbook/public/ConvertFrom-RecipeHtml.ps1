function ConvertFrom-RecipeHtml {
    <#
    .SYNOPSIS
    Extracts the first Schema.org Recipe JSON-LD object from HTML.

    .DESCRIPTION
    Searches application/ld+json scripts for a Recipe object, including one in
    a graph or main entity. Throws when no supported recipe is found.

    .PARAMETER Html
    HTML containing a Schema.org Recipe JSON-LD script.

    .EXAMPLE
    $params = @{ Html = '<script type="application/ld+json">{"@type":"Recipe","name":"Soup"}</script>' }
    ConvertFrom-RecipeHtml @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Html
    )

    $scripts = [regex]::Matches($Html, '<script\b(?<attributes>[^>]*)>(?<content>[\s\S]*?)</script\s*>', 'IgnoreCase')
    foreach ($script in $scripts) {
        if ($script.Groups['attributes'].Value -notmatch '(?i)\btype\s*=\s*(?:["'']application/ld\+json(?:\s*;[^"'']*)?["'']|application/ld\+json(?:\s|$))') { continue }
        try {
            $data = ConvertFrom-Json -InputObject $script.Groups['content'].Value -AsHashtable -ErrorAction Stop
        }
        catch { continue }
        $recipe = Find-ImportRecipe -Value $data
        if ($recipe) { return $recipe }
    }
    throw 'No Schema.org Recipe JSON-LD was found in the HTML.'
}