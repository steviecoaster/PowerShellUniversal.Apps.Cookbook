function Get-RecipeImportImage {
    <#
    .SYNOPSIS
    Downloads and validates a recipe image for import.

    .DESCRIPTION
    Downloads images from supported HTTPS hosts without following redirects.
    Validates the content type and signature and limits downloads to 5 MB.
    Returns a dictionary containing image bytes and a suitable file name.

    .PARAMETER Url
    HTTPS image URL on a supported host.

    .PARAMETER Handler
    Optional HTTP message handler for testing. The handler is disposed after use.

    .EXAMPLE
    $params = @{ Url = 'https://www.kingarthurbaking.com/sites/default/files/recipe_legacy/5-3-large.jpg' }
    Get-RecipeImportImage @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Url,

        [Parameter()]
        [System.Net.Http.HttpMessageHandler]$Handler
    )

    $imageUri = $null
    $allowedHosts = @(
        'hips.hearstapps.com', 'img.buzzfeed.com', 'images.immediate.co.uk', 'img.sndimg.com',
        'kingarthurbaking.com', 'www.kingarthurbaking.com', 'skinnytaste.com', 'www.skinnytaste.com',
        'loveandlemons.com', 'www.loveandlemons.com', 'cdn.loveandlemons.com',
        'recipetineats.com', 'www.recipetineats.com', 'tasty.co', 'www.tasty.co',
        'food.com', 'www.food.com', 'bbcgoodfood.com', 'www.bbcgoodfood.com',
        'delish.com', 'www.delish.com', 'thepioneerwoman.com', 'www.thepioneerwoman.com',
        'food.fnr.sndimg.com', 'allrecipes.com', 'www.allrecipes.com',
        'simplyrecipes.com', 'www.simplyrecipes.com', 'sallysbakingaddiction.com', 'www.sallysbakingaddiction.com'
    )
    if (-not [uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$imageUri) -or
        $imageUri.Scheme -ne 'https' -or -not $imageUri.IsDefaultPort -or $imageUri.UserInfo -or
        $imageUri.DnsSafeHost -notin $allowedHosts) {
        throw 'Image URL is not on a supported HTTPS image host.'
    }

    $limit = 5MB
    if (-not $Handler) {
        $Handler = [System.Net.Http.HttpClientHandler]::new()
        $Handler.AllowAutoRedirect = $false
    }
    $client = [System.Net.Http.HttpClient]::new($Handler)
    $timeout = [System.Threading.CancellationTokenSource]::new([timespan]::FromSeconds(15))
    $request = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Get, $imageUri)
    $response = $null
    $stream = $null
    $output = $null
    try {
        $response = $client.SendAsync($request, [System.Net.Http.HttpCompletionOption]::ResponseHeadersRead, $timeout.Token).GetAwaiter().GetResult()
        $response.EnsureSuccessStatusCode() | Out-Null
        if ($response.Content.Headers.ContentLength -gt $limit) { throw 'Image exceeds the 5 MB limit.' }
        $contentType = [string]$response.Content.Headers.ContentType.MediaType
        if ($contentType -notin @('image/jpeg', 'image/png', 'image/gif', 'image/webp', 'image/bmp', 'image/x-ms-bmp')) {
            throw 'Image has an unsupported content type.'
        }

        $stream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
        $output = [System.IO.MemoryStream]::new()
        $buffer = [byte[]]::new(81920)
        while (($count = $stream.ReadAsync($buffer, 0, $buffer.Length, $timeout.Token).GetAwaiter().GetResult()) -gt 0) {
            if ($output.Length + $count -gt $limit) { throw 'Image exceeds the 5 MB limit.' }
            $output.Write($buffer, 0, $count)
        }
        $bytes = $output.ToArray()
        if ($bytes.Length -lt 12) { throw 'Image data is incomplete.' }
        $signature = [System.BitConverter]::ToString($bytes, 0, 12)
        $extension = switch ($contentType) {
            'image/jpeg' { if ($signature -like 'FF-D8-FF-*') { '.jpg' } }
            'image/png' { if ($signature -like '89-50-4E-47-0D-0A-1A-0A-*') { '.png' } }
            'image/gif' { if ($signature -like '47-49-46-38-37-61-*' -or $signature -like '47-49-46-38-39-61-*') { '.gif' } }
            'image/webp' { if ($signature -match '^52-49-46-46-(?:[0-9A-F]{2}-){4}57-45-42-50$') { '.webp' } }
            { $_ -in @('image/bmp', 'image/x-ms-bmp') } { if ($signature -like '42-4D-*') { '.bmp' } }
        }
        if (-not $extension) { throw 'Image data does not match its content type.' }
        return @{ Bytes = $bytes; FileName = "recipe$extension" }
    }
    finally {
        if ($output) { $output.Dispose() }
        if ($stream) { $stream.Dispose() }
        if ($response) { $response.Dispose() }
        $request.Dispose()
        $timeout.Dispose()
        $client.Dispose()
    }
}