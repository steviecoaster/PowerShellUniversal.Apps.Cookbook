function Import-RecipeFromUrl {
    <#
    .SYNOPSIS
    Previews or imports a recipe from a web page containing Schema.org JSON-LD.

    .DESCRIPTION
    Downloads the page, parses its first Recipe JSON-LD object, and saves a new
    recipe. Preview returns the parsed fields without saving. Use only with URLs
    trusted by the caller; this function is not an SSRF-safe web endpoint.

    .PARAMETER Url
    HTTP or HTTPS address of the recipe page.

    .PARAMETER Preview
    Return parsed recipe fields without saving them.

    .PARAMETER VerifiedSiteOnly
    Limit requests to verified HTTPS recipe sites and do not follow redirects.

    .EXAMPLE
    $params = @{ Url = 'https://example.com/recipe'; Preview = $true }
    Import-RecipeFromUrl @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [uri]$Url,

        [Parameter()]
        [switch]$Preview,

        [Parameter()]
        [switch]$VerifiedSiteOnly
    )

    if (-not $Url.IsAbsoluteUri -or $Url.Scheme -notin @('http', 'https') -or $Url.UserInfo) {
        throw 'Url must be an absolute HTTP or HTTPS URL without embedded credentials.'
    }

    if ($VerifiedSiteOnly) {
        $allowedHosts = @(
            'tasty.co', 'www.tasty.co', 'skinnytaste.com', 'www.skinnytaste.com',
            'loveandlemons.com', 'www.loveandlemons.com', 'food.com', 'www.food.com',
            'kingarthurbaking.com', 'www.kingarthurbaking.com', 'bbcgoodfood.com', 'www.bbcgoodfood.com',
            'recipetineats.com', 'www.recipetineats.com', 'delish.com', 'www.delish.com',
            'thepioneerwoman.com', 'www.thepioneerwoman.com'
        )
        if ($Url.Scheme -ne 'https' -or -not $Url.IsDefaultPort -or $Url.DnsSafeHost -notin $allowedHosts) {
            throw 'Choose an HTTPS URL from a verified recipe site.'
        }
    }

    $request = @{
        Uri = $Url
        TimeoutSec = 20
        MaximumRedirection = if ($VerifiedSiteOnly) { 0 } else { 5 }
        ErrorAction = 'Stop'
    }
    try {
        $response = Invoke-WebRequest @request
    }
    catch {
        if ($VerifiedSiteOnly -and $_.Exception.Response -and [int]$_.Exception.Response.StatusCode -ge 300 -and [int]$_.Exception.Response.StatusCode -lt 400) {
            throw 'The recipe URL redirected. Use the final URL from your browser or paste the page HTML.'
        }
        throw "Could not fetch the recipe page: $($_.Exception.Message) The site may block automated requests; use its page HTML instead."
    }
    $data = ConvertFrom-RecipeHtml -Html $response.Content -ErrorAction Stop
    $recipe = ConvertFrom-RecipeJson -InputObject $data -ErrorAction Stop
    if (-not $recipe.Source) { $recipe.Source = $Url.AbsoluteUri }
    if ($recipe.ImageUrl -and -not [uri]::IsWellFormedUriString($recipe.ImageUrl, [System.UriKind]::Absolute)) {
        try { $recipe.ImageUrl = [uri]::new($Url, $recipe.ImageUrl).AbsoluteUri }
        catch { Write-Verbose "Could not resolve the recipe image URL: $($_.Exception.Message)" }
    }

    if ($Preview) { return $recipe }
    Import-Recipe -Recipe $recipe -ErrorAction Stop
}