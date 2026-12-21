function Show-RecipeImportModal {
    <#
    .SYNOPSIS
    Opens the recipe import dialog.

    .DESCRIPTION
    Displays a dialog to preview a recipe from a supported URL, HTML, or JSON,
    then review and import its fields and optional image.

    .PARAMETER SyncId
    Component identifiers to refresh after importing a recipe.

    .EXAMPLE
    $params = @{ SyncId = @('home') }
    Show-RecipeImportModal @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [string[]]$SyncId = @()
    )

    Show-UDModal -FullWidth -MaxWidth md -Persistent -Header {
        New-UDTypography -Text 'Import Recipe' -Variant h5 -ClassName 'modal-title'
    } -Content {
        New-UDElement -Tag 'div' -Attributes @{ className = 'import-dialog' } -Content {
            New-UDTextbox -Id 'importUrl' -Label 'Recipe URL' -Placeholder 'https://...' -FullWidth

            New-UDElement -Tag 'div' -Attributes @{ className = 'import-sites' } -Content {
                New-UDTypography -Text 'Supported recipe sites' -Variant subtitle2 -ClassName 'import-sites-title'
                New-UDElement -Tag 'div' -Attributes @{ className = 'import-site-list' } -Content {
                    foreach ($site in @('Tasty', 'Skinnytaste', 'Love and Lemons', 'Food.com', 'King Arthur Baking', 'Good Food', 'RecipeTin Eats', 'Delish', 'The Pioneer Woman')) {
                        New-UDChip -Label $site -Variant outlined -Size small
                    }
                }
                New-UDTypography -Text "Not all recipe urls are guaranteed to work." -Variant body2 -ClassName 'import-sites-note'
            }

            New-UDTypography -Text 'Or paste recipe HTML or JSON' -Variant subtitle2 -ClassName 'import-input-title'
            New-UDTextbox -Id 'importText' -Label 'HTML or JSON' -FullWidth -Multiline -Rows 5
        }
    } -Footer {
        New-UDElement -Tag 'div' -Attributes @{ className = 'modal-actions-end' } -Content {
            New-UDButton -Text 'Cancel' -Variant outlined -OnClick { Hide-UDModal }
            New-UDButton -Id 'importPreviewButton' -Text 'Preview' -Variant contained -OnClick {
                $url = [string](Get-UDElement -Id 'importUrl').Value
                $text = [string](Get-UDElement -Id 'importText').Value
                if ((-not [string]::IsNullOrWhiteSpace($url)) -eq (-not [string]::IsNullOrWhiteSpace($text))) {
                    Show-UDToast -Message 'Enter a URL or paste HTML or JSON.' -Duration 5000 -BackgroundColor '#C62828'
                    return
                }

                Set-UDElement -Id 'importPreviewButton' -Properties @{ disabled = $true }
                try {
                    if (-not [string]::IsNullOrWhiteSpace($url)) {
                        $params = @{ Url = $url.Trim(); Preview = $true; VerifiedSiteOnly = $true; ErrorAction = 'Stop' }
                        $recipe = Import-RecipeFromUrl @params
                    }
                    else {
                        $text = $text.Trim()
                        if ($text.StartsWith('<')) {
                            $data = ConvertFrom-RecipeHtml -Html $text -ErrorAction Stop
                            $recipe = ConvertFrom-RecipeJson -InputObject $data -ErrorAction Stop
                        }
                        else {
                            $recipe = ConvertFrom-RecipeJson -InputObject $text -ErrorAction Stop
                        }
                    }

                    Hide-UDModal
                    Show-UDModal -FullWidth -MaxWidth xl -Persistent -Header {
                        New-UDTypography -Text 'Review Recipe' -Variant h5 -ClassName 'modal-title'
                    } -Content {
                        New-UDForm -Id 'recipeImportForm' -SubmitText 'Import Recipe' -Content {
                            New-UDGrid -Container -Spacing 2 -Content {
                                New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 6 -Content {
                                    New-UDTypography -Text 'Recipe details' -Variant h6 -ClassName 'recipe-editor-heading'
                                    New-UDTextbox -Id 'ImportTitle' -Label 'Title' -FullWidth -Value $recipe.Title
                                    New-UDTextbox -Id 'ImportDescription' -Label 'Description' -FullWidth -Multiline -Rows 3 -Value $recipe.Description
                                    New-UDTextbox -Id 'ImportSource' -Label 'Source' -FullWidth -Value $recipe.Source
                                    New-UDTextbox -Id 'ImportImageUrl' -Label 'Image URL (optional)' -HelperText 'Clear to skip the image; supported image hosts only.' -FullWidth -Value $recipe.ImageUrl
                                    New-UDTextbox -Id 'ImportTags' -Label 'Tags (comma separated)' -FullWidth -Value $recipe.Tags
                                    New-UDGrid -Container -Spacing 2 -Content {
                                        New-UDGrid -Item -ExtraSmallSize 6 -SmallSize 4 -Content {
                                            New-UDTextbox -Id 'ImportPrepTime' -Label 'Prep (min)' -Value $recipe.PrepTimeMin
                                        }
                                        New-UDGrid -Item -ExtraSmallSize 6 -SmallSize 4 -Content {
                                            New-UDTextbox -Id 'ImportCookTime' -Label 'Cook (min)' -Value $recipe.CookTimeMin
                                        }
                                        New-UDGrid -Item -ExtraSmallSize 6 -SmallSize 4 -Content {
                                            New-UDTextbox -Id 'ImportServings' -Label 'Servings' -Value $recipe.Servings
                                        }
                                    }
                                }
                                New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 6 -Content {
                                    New-UDTypography -Text 'Ingredients & directions' -Variant h6 -ClassName 'recipe-editor-heading'
                                    New-UDTextbox -Id 'ImportIngredients' -Label 'Ingredients' -FullWidth -Multiline -Rows 8 -Value $recipe.Ingredients
                                    New-UDTextbox -Id 'ImportInstructions' -Label 'Directions' -FullWidth -Multiline -Rows 8 -Value $recipe.Instructions
                                }
                            }
                        } -OnSubmit {
                            $title = ([string]$EventData.ImportTitle).Trim()
                            if (-not $title) {
                                Show-UDToast -Message 'Title is required.' -Duration 3000 -BackgroundColor '#C62828'
                                return
                            }
                            $import = @{
                                Title = $title
                                Description = [string]$EventData.ImportDescription
                                Source = [string]$EventData.ImportSource
                                ImageUrl = [string]$EventData.ImportImageUrl
                                Tags = [string]$EventData.ImportTags
                                PrepTimeMin = ConvertTo-Int $EventData.ImportPrepTime
                                CookTimeMin = ConvertTo-Int $EventData.ImportCookTime
                                Servings = ConvertTo-Int $EventData.ImportServings
                                Ingredients = [string]$EventData.ImportIngredients
                                Instructions = [string]$EventData.ImportInstructions
                            }
                            try {
                                $imageWarnings = @()
                                Import-Recipe -Recipe $import -WarningVariable imageWarnings -WarningAction SilentlyContinue -ErrorAction Stop | Out-Null
                                Hide-UDModal
                                if ($imageWarnings.Count -gt 0) {
                                    Show-UDToast -Message 'Recipe imported, but its image could not be saved.' -Duration 6000 -BackgroundColor '#A84631'
                                }
                                else {
                                    Show-UDToast -Message 'Recipe imported.' -Duration 2500
                                }
                                foreach ($id in $SyncId) {
                                    if ($id) { Sync-UDElement -Id $id -ErrorAction SilentlyContinue }
                                }
                            }
                            catch {
                                Show-UDToast -Message "Import failed: $($_.Exception.Message)" -Duration 5000 -BackgroundColor '#C62828'
                            }
                        }
                    } -Footer {
                        New-UDElement -Tag 'div' -Attributes @{ className = 'modal-actions-end' } -Content {
                            New-UDButton -Text 'Cancel' -Variant outlined -OnClick { Hide-UDModal }
                            New-UDButton -Text 'Import Recipe' -Variant contained -OnClick { Invoke-UDForm -Id 'recipeImportForm' }
                        }
                    }
                }
                catch {
                    Set-UDElement -Id 'importPreviewButton' -Properties @{ disabled = $false }
                    Show-UDToast -Message "Preview failed: $($_.Exception.Message)" -Duration 6000 -BackgroundColor '#C62828'
                }
            }
        }
    }
}