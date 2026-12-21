<#
.SYNOPSIS
Tests recipe import endpoints and dialog callbacks.

.DESCRIPTION
Uses mocked PSU controls, network requests, and storage to verify JSON and HTML
imports, image warnings, URL restrictions, and the review workflow. Run in a
fresh PowerShell process.

.EXAMPLE
.\tests\Test-RecipeImportApi.ps1
#>
$ErrorActionPreference = 'Stop'
$jsonEndpoint = Join-Path $PSScriptRoot '..' 'Import-RecipeJsonApi.ps1'
$htmlEndpoint = Join-Path $PSScriptRoot '..' 'Import-RecipeHtmlApi.ps1'
$moduleRoot = Join-Path $PSScriptRoot '..' 'App' 'PowerShellUniversal.Apps.Cookbook'
foreach ($file in @('private/Find-ImportRecipe.ps1', 'private/ConvertTo-ImportMinute.ps1', 'private/Get-ImportInstruction.ps1', 'public/ConvertFrom-RecipeHtml.ps1', 'public/ConvertFrom-RecipeJson.ps1', 'public/Import-Recipe.ps1', 'public/Import-RecipeFromUrl.ps1')) {
    . (Join-Path $moduleRoot $file)
}

function Import-Module { param([Parameter()][string]$Name) }
function Save-Recipe {
    param([Parameter()][string]$Title, [Parameter()][string]$Description, [Parameter()][string]$Source,
        [Parameter()][int]$PrepTimeMin, [Parameter()][int]$CookTimeMin, [Parameter()][int]$Servings)
    $script:saved = $PSBoundParameters
    return 42
}
function Set-RecipeIngredientsFromText {
    param([Parameter()][int]$RecipeId, [Parameter()][string]$Text)
    $script:ingredients = $Text
}
function Set-RecipeStepsFromText {
    param([Parameter()][int]$RecipeId, [Parameter()][string]$Text)
    if ($script:failSteps) { throw 'Simulated storage failure' }
    $script:steps = $Text
}
function Set-RecipeTagFromText {
    param([Parameter()][int]$RecipeId, [Parameter()][string]$Text)
    $script:tags = $Text
}
function Get-RecipeImportImage {
    [CmdletBinding()]
    param([Parameter()][string]$Url)
    if ($script:failImage) { throw 'Simulated image failure' }
    @{ Bytes = [byte[]](1, 2, 3); FileName = 'recipe.jpg' }
}
function Set-RecipeImage {
    [CmdletBinding()]
    param([Parameter()][int]$RecipeId, [Parameter()][byte[]]$Bytes, [Parameter()][string]$OriginalFileName)
    if ($script:failImageSave) { throw 'Simulated image storage failure' }
    $script:imageSaved = @{ RecipeId = $RecipeId; FileName = $OriginalFileName }
}
function Remove-Recipe {
    param([Parameter()][int]$RecipeId)
    $script:removed = $RecipeId
}
function New-PSUApiResponse {
    param([Parameter()][int]$StatusCode, [Parameter()][string]$ContentType, [Parameter()][string]$Body)
    [pscustomobject]@{ StatusCode = $StatusCode; Body = $Body }
}

$json = @{
    '@type' = 'Recipe'; name = 'Soup'; prepTime = 'PT15M'; cookTime = 'PT1H'
    recipeYield = '4 servings'; recipeIngredient = @('1 cup water', '2 carrots')
    recipeInstructions = @(@{ '@type' = 'HowToSection'; itemListElement = @(@{ text = 'Chop' }, @{ text = 'Simmer' }) })
    keywords = @('vegetarian', 'easy'); recipeCategory = @('Dinner', 'Lunch')
    image = @(@{ '@type' = 'ImageObject'; url = 'https://hips.hearstapps.com/soup.jpg' })
} | ConvertTo-Json -Depth 10 -Compress

$Body = $json
$response = . $jsonEndpoint
if ($response.StatusCode -ne 201 -or ($response.Body | ConvertFrom-Json).recipeId -ne 42) { throw 'JSON import failed.' }
if ($saved.Title -ne 'Soup' -or $saved.PrepTimeMin -ne 15 -or $saved.CookTimeMin -ne 60 -or $saved.Servings -ne 4) { throw 'Recipe fields were not mapped correctly.' }
if ($ingredients -ne "1 cup water`n2 carrots" -or $steps -ne "Chop`nSimmer" -or $tags -ne '') { throw 'Recipe lists or empty tags were not mapped correctly.' }
if ($imageSaved.RecipeId -ne 42 -or $imageSaved.FileName -ne 'recipe.jpg') { throw 'Recipe image was not saved.' }

$script:failImage = $true
$Body = $json
$response = . $jsonEndpoint
if ($response.StatusCode -ne 201 -or -not ($response.Body | ConvertFrom-Json).warning) { throw 'Image failure did not preserve the JSON import and report a warning.' }
$script:failImage = $false
$script:failImageSave = $true
$response = . $jsonEndpoint
if ($response.StatusCode -ne 201 -or -not ($response.Body | ConvertFrom-Json).warning) { throw 'Image storage failure did not preserve the recipe and report a warning.' }
$script:failImageSave = $false

$metadata = @{
    '@type' = 'Recipe'; name = 'Soup'
    keywords = @('content-type: Recipe', 'locale: US', 'displayType: recipe', 'shortTitle: Soup', 'contentId: 123', 'subsection: Recipes', 'sponsored: false', 'isSyndicated: false', 'FILTERTIME: >1HR', 'TOTALTIME: 45', 'collection: Dinner Ideas', 'CATEGORY: baking', 'OCCASION: Thanksgiving', 'collection:', 'pepper, quick')
    recipeCategory = @('dinner'); recipeCuisine = 'American'
}
$parsed = ConvertFrom-RecipeJson -InputObject $metadata
if ($parsed.Tags -ne '' -or $parsed.ImageUrl -ne '') { throw 'Missing image or recipe tags were not handled correctly.' }
$Body = $metadata | ConvertTo-Json -Depth 10 -Compress
$script:imageSaved = $null
$response = . $jsonEndpoint
if ($response.StatusCode -ne 201 -or ($response.Body | ConvertFrom-Json).warning -or $imageSaved) { throw 'A recipe without an image did not import normally.' }
foreach ($case in @(
    @{ Image = 'https://example.com/image.jpg'; Expected = 'https://example.com/image.jpg' },
    @{ Image = @(@{}, @{ contentUrl = 'https://example.com/image.png' }); Expected = 'https://example.com/image.png' },
    @{ Image = @{ url = ''; contentUrl = 'https://example.com/fallback.png' }; Expected = 'https://example.com/fallback.png' },
    @{ Image = @('https://example.com/first.jpg', 'https://example.com/second.jpg'); Expected = 'https://example.com/first.jpg' }
)) {
    $inputRecipe = @{ '@type' = 'Recipe'; name = 'Soup'; image = $case.Image }
    if ((ConvertFrom-RecipeJson -InputObject $inputRecipe).ImageUrl -ne $case.Expected) { throw 'Recipe image metadata was not parsed correctly.' }
}

$html = '<script type="application/ld+json">invalid</script><script type="application/ld+json; charset=utf-8">{"@graph":[' + $json + ']}</script>'
$Body = @{ html = $html } | ConvertTo-Json -Depth 10 -Compress
$response = . $htmlEndpoint
if ($response.StatusCode -ne 201 -or $saved.Title -ne 'Soup') { throw 'HTML import failed.' }
$script:failImage = $true
$response = . $htmlEndpoint
if ($response.StatusCode -ne 201 -or -not ($response.Body | ConvertFrom-Json).warning) { throw 'Image failure did not preserve the HTML import and report a warning.' }
$script:failImage = $false

foreach ($Body in @('{', '{"@type":"Recipe"}', '{"@type":"Recipe","name":"Soup","prepTime":"invalid"}')) {
    $response = . $jsonEndpoint
    if ($response.StatusCode -ne 400) { throw "Invalid input was not rejected: $Body" }
}
$Body = '{"html":"<html></html>"}'
$response = . $htmlEndpoint
if ($response.StatusCode -ne 400) { throw 'Invalid HTML was not rejected.' }

function Invoke-WebRequest {
    param([Parameter()][uri]$Uri, [Parameter()][int]$TimeoutSec, [Parameter()][int]$MaximumRedirection)
    $script:lastRedirectLimit = $MaximumRedirection
    $script:webRequestCount++
    if ($script:failWebRequest) { throw 'HTTP 403 Forbidden' }
    [pscustomobject]@{ Content = $script:html }
}
$script:html = $html
$params = @{ Url = 'https://example.com/soup'; Preview = $true }
$preview = Import-RecipeFromUrl @params
if ($preview.Title -ne 'Soup' -or $preview.Source -ne 'https://example.com/soup') { throw 'URL preview failed.' }
$params.Remove('Preview')
if ((Import-RecipeFromUrl @params) -ne 42 -or $saved.Source -ne 'https://example.com/soup') { throw 'URL import failed.' }
$params = @{ Url = 'https://www.food.com/recipe/test'; Preview = $true; VerifiedSiteOnly = $true }
$preview = Import-RecipeFromUrl @params
if ($preview.Title -ne 'Soup' -or $lastRedirectLimit -ne 0) { throw 'Verified URL preview did not disable redirects.' }
$originalHtml = $script:html
$script:html = '<script type="application/ld+json">{"@type":"Recipe","name":"Soup","image":"/image.jpg"}</script>'
$preview = Import-RecipeFromUrl @params
if ($preview.ImageUrl -ne 'https://www.food.com/image.jpg') { throw 'Relative image URL was not resolved against the recipe page.' }
$script:html = '<script type="application/ld+json">{"@type":"Recipe","name":"Soup","image":"http://[invalid"}</script>'
$preview = Import-RecipeFromUrl @params
if ($preview.Title -ne 'Soup' -or $preview.ImageUrl -ne 'http://[invalid') { throw 'Invalid optional image blocked the recipe preview.' }
$script:html = $originalHtml
foreach ($url in @('http://www.food.com/test', 'https://www.food.com:8443/test', 'https://www.food.com.evil.example/test', 'https://127.0.0.1/', 'https://food.com@localhost/')) {
    $count = $webRequestCount
    try { Import-RecipeFromUrl -Url $url -VerifiedSiteOnly -Preview | Out-Null; throw 'Unsafe URL was accepted.' }
    catch { if ($_.Exception.Message -eq 'Unsafe URL was accepted.') { throw } }
    if ($webRequestCount -ne $count) { throw 'Unsafe URL reached the network.' }
}
$params = @{ Url = 'https://example.com/soup' }
foreach ($url in @('file:///recipe', 'https://user:password@example.com/recipe')) {
    try { Import-RecipeFromUrl -Url $url | Out-Null; throw 'Invalid URL was accepted.' }
    catch { if ($_.Exception.Message -eq 'Invalid URL was accepted.') { throw } }
}
$script:failWebRequest = $true
try { Import-RecipeFromUrl @params | Out-Null; throw 'Fetch failure was ignored.' }
catch { if ($_.Exception.Message -notmatch 'HTTP 403 Forbidden.*page HTML') { throw } }

$script:failWebRequest = $false
. (Join-Path $moduleRoot 'public/ConvertTo-Int.ps1')
. (Join-Path $moduleRoot 'public/Show-RecipeImportModal.ps1')
$script:buttons = @{}
$script:fields = @{}
$script:values = @{}
$script:syncs = @()
$script:siteLabels = @()
$script:modalDepth = 0
function Show-UDModal {
    param([Parameter()][switch]$FullWidth, [Parameter()][switch]$Persistent, [Parameter()][string]$MaxWidth,
        [Parameter()][scriptblock]$Header, [Parameter()][scriptblock]$Content, [Parameter()][scriptblock]$Footer)
    $script:modalDepth++
    & $Footer; & $Header; & $Content
}
function New-UDElement {
    param([Parameter()][string]$Tag, [Parameter()][hashtable]$Attributes, [Parameter()][scriptblock]$Content)
    if ($Content) { & $Content }
}
function New-UDTypography { param([Parameter()][string]$Text, [Parameter()][string]$Variant, [Parameter()][string]$ClassName) }
function New-UDChip { param([Parameter()][string]$Label, [Parameter()][string]$Variant, [Parameter()][string]$Size) $script:siteLabels += $Label }
function New-UDTextbox {
    param([Parameter()][string]$Id, [Parameter()][string]$Label, [Parameter()][string]$Placeholder, [Parameter()][string]$HelperText,
        [Parameter()][switch]$FullWidth, [Parameter()][switch]$Multiline, [Parameter()][int]$Rows, [Parameter()][object]$Value)
    $script:fields[$Id] = $Value
}
function New-UDButton {
    param([Parameter()][string]$Id, [Parameter()][string]$Text, [Parameter()][string]$Variant, [Parameter()][scriptblock]$OnClick)
    $script:buttons[$Text] = $OnClick
}
function New-UDGrid {
    param([Parameter()][switch]$Container, [Parameter()][switch]$Item, [Parameter()][int]$Spacing,
        [Parameter()][int]$ExtraSmallSize, [Parameter()][int]$SmallSize, [Parameter()][int]$MediumSize, [Parameter()][scriptblock]$Content)
    & $Content
}
function New-UDForm {
    param([Parameter()][string]$Id, [Parameter()][string]$SubmitText, [Parameter()][scriptblock]$Content, [Parameter()][scriptblock]$OnSubmit)
    $script:submitImport = $OnSubmit
    & $Content
}
function Get-UDElement { param([Parameter()][string]$Id) [pscustomobject]@{ Value = $script:values[$Id] } }
function Set-UDElement { param([Parameter()][string]$Id, [Parameter()][hashtable]$Properties) }
function Hide-UDModal { $script:modalHidden = $true; $script:modalDepth = [math]::Max(0, $script:modalDepth - 1) }
function Show-UDToast { param([Parameter()][string]$Message, [Parameter()][int]$Duration, [Parameter()][string]$BackgroundColor) $script:toast = $Message }
function Sync-UDElement { [CmdletBinding()] param([Parameter()][string]$Id) $script:syncs += $Id }

$SyncId = @('home')
Show-RecipeImportModal -SyncId $SyncId
if ($siteLabels.Count -ne 9 -or $siteLabels -notcontains 'Food.com' -or $siteLabels -notcontains 'The Pioneer Woman' -or $siteLabels -contains 'Allrecipes') { throw 'The verified-site list is incorrect.' }
$script:values = @{ importUrl = 'https://www.food.com/recipe/test'; importText = '' }
$script:saved = $null
& $script:buttons['Preview']
if ($fields.ImportTitle -ne 'Soup' -or $fields.ImportImageUrl -ne 'https://hips.hearstapps.com/soup.jpg' -or $fields.ImportIngredients -ne "1 cup water`n2 carrots" -or $saved -or $modalDepth -ne 1) { throw 'URL preview did not replace the input dialog without saving.' }
if ($lastRedirectLimit -ne 0) { throw 'The dialog did not use restricted URL fetching.' }
$EventData = @{
    ImportTitle = 'Edited Soup'; ImportDescription = ''; ImportSource = $fields.ImportSource; ImportImageUrl = $fields.ImportImageUrl; ImportTags = 'my dinner'
    ImportPrepTime = 15; ImportCookTime = 60; ImportServings = 4
    ImportIngredients = $fields.ImportIngredients; ImportInstructions = $fields.ImportInstructions
}
$script:modalHidden = $false
& $script:submitImport
if ($saved.Title -ne 'Edited Soup' -or $tags -ne 'my dinner' -or $imageSaved.RecipeId -ne 42 -or -not $modalHidden -or $modalDepth -ne 0 -or $syncs -notcontains 'home') { throw 'Import submission did not save edited fields, image, and refresh.' }

Show-RecipeImportModal -SyncId $SyncId
$script:values = @{ importUrl = 'https://www.food.com/recipe/test'; importText = '' }
& $script:buttons['Preview']
$script:failImage = $true
$script:modalHidden = $false
& $script:submitImport
if (-not $modalHidden -or $toast -ne 'Recipe imported, but its image could not be saved.' -or $modalDepth -ne 0) { throw 'Image failure did not report a successful import with a warning.' }
$script:failImage = $false

Show-RecipeImportModal -SyncId $SyncId
$script:values = @{ importUrl = 'https://www.food.com/recipe/test'; importText = '' }
& $script:buttons['Preview']
$EventData.ImportImageUrl = ''
$script:imageSaved = $null
& $script:submitImport
if ($imageSaved -or $toast -ne 'Recipe imported.' -or $modalDepth -ne 0) { throw 'Clearing the optional image URL did not skip image import.' }
$EventData.ImportImageUrl = 'https://hips.hearstapps.com/soup.jpg'

Show-RecipeImportModal -SyncId $SyncId
$script:values = @{ importUrl = 'https://www.food.com/recipe/test'; importText = '' }
& $script:buttons['Preview']
$script:failSteps = $true
$script:modalHidden = $false
$script:removed = 0
& $script:submitImport
if ($toast -notlike 'Import failed:*' -or $removed -ne 42 -or $modalHidden -or $modalDepth -ne 1) { throw 'Failed import did not preserve the review screen and clean up.' }
$script:failSteps = $false
& $script:buttons['Cancel']
if ($modalDepth -ne 0) { throw 'Cancel did not close the review dialog.' }

foreach ($inputText in @($json, $html)) {
    Show-RecipeImportModal -SyncId $SyncId
    $script:values = @{ importUrl = ''; importText = $inputText }
    $script:saved = $null
    & $script:buttons['Preview']
    if ($fields.ImportTitle -ne 'Soup' -or $saved) { throw 'Pasted recipe preview failed.' }
    & $script:buttons['Cancel']
}
Show-RecipeImportModal -SyncId $SyncId
$script:values = @{ importUrl = 'https://127.0.0.1/'; importText = '' }
$count = $webRequestCount
& $script:buttons['Preview']
if ($webRequestCount -ne $count -or $toast -notlike 'Preview failed:*') { throw 'The dialog accepted an unsafe URL.' }
& $script:buttons['Cancel']
Show-RecipeImportModal -SyncId $SyncId
$script:values = @{ importUrl = 'https://www.food.com/recipe/test'; importText = $json }
$count = $webRequestCount
& $script:buttons['Preview']
if ($webRequestCount -ne $count -or $toast -ne 'Enter a URL or paste HTML or JSON.') { throw 'The dialog accepted multiple inputs.' }
& $script:buttons['Cancel']

$script:failSteps = $true
$Body = $json
$response = . $jsonEndpoint
if ($response.StatusCode -ne 500 -or $removed -ne 42) { throw 'Storage failure did not trigger cleanup.' }

'Recipe import API tests passed.'