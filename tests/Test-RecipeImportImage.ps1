<#
.SYNOPSIS
Tests recipe image download safeguards.

.DESCRIPTION
Uses a mocked HTTP handler to check supported image formats, URL restrictions,
redirect rejection, content validation, and size limits without network access.
Run in a fresh PowerShell process.

.EXAMPLE
.\tests\Test-RecipeImportImage.ps1
#>
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..' 'App' 'PowerShellUniversal.Apps.Cookbook' 'private' 'Get-RecipeImportImage.ps1')

Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Net;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Threading;
using System.Threading.Tasks;

public sealed class RecipeImageTestHandler : HttpMessageHandler
{
    public byte[] Bytes;
    public string MediaType;
    public HttpStatusCode Status = HttpStatusCode.OK;
    public bool UnknownLength;
    public bool Called;

    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken token)
    {
        Called = true;
        var stream = new MemoryStream(Bytes ?? Array.Empty<byte>());
        HttpContent content = UnknownLength ? new RecipeImageUnknownLengthContent(stream) : new StreamContent(stream);
        if (MediaType != null) content.Headers.ContentType = new MediaTypeHeaderValue(MediaType);
        return Task.FromResult(new HttpResponseMessage(Status) { Content = content });
    }
}

public sealed class RecipeImageUnknownLengthContent : StreamContent
{
    public RecipeImageUnknownLengthContent(Stream stream) : base(stream) { }
    protected override bool TryComputeLength(out long length) { length = 0; return false; }
}
'@

$url = 'https://hips.hearstapps.com/image'
foreach ($test in @(
    @{ Type = 'image/jpeg'; Extension = '.jpg'; Bytes = [byte[]](0xff,0xd8,0xff,0,0,0,0,0,0,0,0,0) },
    @{ Type = 'image/png'; Extension = '.png'; Bytes = [byte[]](0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a,0,0,0,0) },
    @{ Type = 'image/gif'; Extension = '.gif'; Bytes = [byte[]](0x47,0x49,0x46,0x38,0x39,0x61,0,0,0,0,0,0) },
    @{ Type = 'image/webp'; Extension = '.webp'; Bytes = [byte[]](0x52,0x49,0x46,0x46,0,0,0,0,0x57,0x45,0x42,0x50) },
    @{ Type = 'image/bmp'; Extension = '.bmp'; Bytes = [byte[]](0x42,0x4d,0,0,0,0,0,0,0,0,0,0) }
)) {
    $handler = [RecipeImageTestHandler]::new()
    $handler.Bytes = $test.Bytes
    $handler.MediaType = $test.Type
    $params = @{ Url = $url; Handler = $handler }
    $image = Get-RecipeImportImage @params
    if ($image.FileName -ne "recipe$($test.Extension)" -or $image.Bytes.Length -ne $test.Bytes.Length) { throw "Image format failed: $($test.Type)" }
}

foreach ($badUrl in @('http://hips.hearstapps.com/a', 'https://127.0.0.1/a', 'https://hips.hearstapps.com.evil.example/a', 'https://hips.hearstapps.com:8443/a', 'https://hips.hearstapps.com@localhost/a', 'file:///image.jpg')) {
    $handler = [RecipeImageTestHandler]::new()
    $rejected = $false
    try { Get-RecipeImportImage -Url $badUrl -Handler $handler | Out-Null } catch { $rejected = $true }
    if (-not $rejected -or $handler.Called) { throw "Unsafe image URL was not rejected before fetching: $badUrl" }
}

$jpeg = [byte[]](0xff,0xd8,0xff,0,0,0,0,0,0,0,0,0)
foreach ($test in @(
    @{ Type = 'text/html'; Bytes = $jpeg; Status = 200 },
    @{ Type = 'image/png'; Bytes = $jpeg; Status = 200 },
    @{ Type = 'image/jpeg'; Bytes = [byte[]](0xff,0xd8,0xff); Status = 200 },
    @{ Type = 'image/jpeg'; Bytes = $jpeg; Status = 302 }
)) {
    $handler = [RecipeImageTestHandler]::new()
    $handler.Bytes = $test.Bytes
    $handler.MediaType = $test.Type
    $handler.Status = [System.Net.HttpStatusCode]$test.Status
    $rejected = $false
    try { Get-RecipeImportImage -Url $url -Handler $handler | Out-Null } catch { $rejected = $true }
    if (-not $rejected) { throw 'Invalid content or redirect was accepted.' }
}

foreach ($unknownLength in @($false, $true)) {
    $handler = [RecipeImageTestHandler]::new()
    $handler.Bytes = [byte[]]::new(5MB + 1)
    [Array]::Copy($jpeg, $handler.Bytes, $jpeg.Length)
    $handler.MediaType = 'image/jpeg'
    $handler.UnknownLength = $unknownLength
    $rejected = $false
    try { Get-RecipeImportImage -Url $url -Handler $handler | Out-Null } catch { $rejected = $_.Exception.Message -like '*5 MB limit*' }
    if (-not $rejected) { throw "Oversized image was accepted (unknown length: $unknownLength)." }
}

'Recipe image download tests passed.'