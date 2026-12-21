function Show-RecipeModal {
    <#
    .SYNOPSIS
    Opens the add or edit recipe dialog.

    .DESCRIPTION
    Displays a PowerShell Universal modal for editing recipe details, ingredients,
    directions, tags, and an existing recipe's image.

    .PARAMETER RecipeId
    Identifier of the recipe to edit. Zero opens the add dialog.

    .PARAMETER SyncId
    Component identifiers to refresh after the dialog closes or saves changes.

    .PARAMETER DeleteRedirectUrl
    Optional app-relative URL to navigate to after deleting the recipe.

    .EXAMPLE
    $params = @{ RecipeId = 42; SyncId = @('recipeView') }
    Show-RecipeModal @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [int]$RecipeId = 0,

        [Parameter()]
        [string[]]$SyncId = @(),

        [Parameter()]
        [string]$DeleteRedirectUrl
    )

    $isEdit = $RecipeId -gt 0

    $recipe = $null
    $ingredientsText = ""
    $stepsText = ""
    $tagsText = ""

    if ($isEdit) {
        $recipe = Get-RecipeById -RecipeId $RecipeId

        $ingredients = Get-RecipeIngredient -RecipeId $RecipeId
        $steps       = Get-RecipeStep -RecipeId $RecipeId
        $tags        = Get-RecipeTag -RecipeId $RecipeId

        $ingredientsText = ConvertTo-IngredientText -Ingredients $ingredients
        $stepsText       = ConvertTo-StepText -Steps $steps
        $tagsText        = ConvertTo-TagText -Tags $tags
    }

    Show-UDModal -FullWidth -MaxWidth xl -Header {
        New-UDTypography -Text ($isEdit ? "Edit Recipe" : "Add Recipe") -Variant h5 -ClassName "modal-title"
    } -Content {

        New-UDForm -Id "recipeForm" -SubmitText "Save Recipe" -Content {

            New-UDGrid -Container -Spacing 2 -Content {

                # LEFT COLUMN
                New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 6 -ClassName "recipe-editor-column" -Content {

                    New-UDTypography -Text "Recipe details" -Variant h6 -ClassName "recipe-editor-heading"

                    # IMAGE BLOCK (only when editing)
                    if ($isEdit) {

                        $imgPath = Get-RecipeImagePath -RecipeId $RecipeId

                        New-UDElement -Tag "div" -Attributes @{ className = "recipe-editor-media" } -Content {
                            New-UDDynamic -Id "recipeImage" -ArgumentList @($RecipeId) -Content {
                                $ImageRecipeId = [int]$ArgumentList[0]
                                $imagePath = Get-RecipeImagePath -RecipeId $ImageRecipeId
                                if ($imagePath) {
                                    $imageRecipe = Get-RecipeById -RecipeId $ImageRecipeId
                                    New-UDImage -Path $imagePath -ClassName "modal-image" -Attributes @{ alt = $imageRecipe.Title }
                                }
                                else {
                                    New-UDElement -Tag "div" -Attributes @{ className = "modal-image-placeholder" } -Content { }
                                }
                            }

                            New-UDElement -Tag "div" -Attributes @{ className = "recipe-editor-media-actions" } -Content {
                                New-UDUpload -Text "Upload Image" -Accept "image/*" -Variant outlined -OnUpload {

                                    $data = $Body | ConvertFrom-Json

                                    if (-not $data -or -not $data.Data) {
                                        Show-UDToast -Message "Upload failed: no file data received." -Duration 5000 -BackgroundColor "#C62828"
                                        return
                                    }

                                    $bytes = [System.Convert]::FromBase64String($data.Data)

                                    if (-not $bytes -or $bytes.Length -eq 0) {
                                        Show-UDToast -Message "Upload failed: decoded file was empty." -Duration 5000 -BackgroundColor "#C62828"
                                        return
                                    }

                                    Set-RecipeImage -RecipeId $RecipeId -Bytes $bytes -OriginalFileName $data.Name

                                    Show-UDToast -Message "Image saved!" -Duration 2000

                                    Set-UDElement -Id "removeRecipeImage" -Properties @{ disabled = $false }
                                    Sync-UDElement -Id "recipeImage" -ArgumentList @($RecipeId)
                                }

                                New-UDButton -Id "removeRecipeImage" -Text "Remove Image" -Variant text -Disabled:(!$imgPath) -OnClick {
                                    Remove-RecipeImage -RecipeId $RecipeId
                                    Show-UDToast -Message "Image removed" -Duration 2000

                                    Set-UDElement -Id "removeRecipeImage" -Properties @{ disabled = $true }
                                    Sync-UDElement -Id "recipeImage" -ArgumentList @($RecipeId)
                                }
                            }
                        }
                    }
                    else {
                        New-UDTypography -Text "A photo can be added after saving." -Variant body2 -ClassName "recipe-editor-photo-note"
                    }

                    # Fields
                    New-UDTextbox -Id "Title" -Label "Title" -FullWidth -Value ($recipe.Title ?? "")
                    New-UDTextbox -Id "Description" -Label "Description" -FullWidth -Value ($recipe.Description ?? "")
                    New-UDTextbox -Id "Source" -Label "Source" -FullWidth -Value ($recipe.Source ?? "")
                    New-UDTextbox -Id "Tags" -Label "Tags (comma separated)" -FullWidth -Value $tagsText

                    New-UDGrid -Container -Spacing 2 -Content {
                        New-UDGrid -Item -ExtraSmallSize 6 -SmallSize 4 -Content {
                            New-UDTextbox -Id "PrepTimeMin" -Label "Prep (min)" -Value ($recipe.PrepTimeMin ?? "")
                        }
                        New-UDGrid -Item -ExtraSmallSize 6 -SmallSize 4 -Content {
                            New-UDTextbox -Id "CookTimeMin" -Label "Cook (min)" -Value ($recipe.CookTimeMin ?? "")
                        }
                        New-UDGrid -Item -ExtraSmallSize 6 -SmallSize 4 -Content {
                            New-UDTextbox -Id "Servings" -Label "Servings" -Value ($recipe.Servings ?? "")
                        }
                    }

                    New-UDTextbox -Id "Notes" -Label "Notes" -FullWidth -Multiline -Rows 4 -Value ($recipe.Notes ?? "")
                }

                # RIGHT COLUMN
                New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 6 -ClassName "recipe-editor-column" -Content {
                    New-UDTypography -Text "Ingredients & directions" -Variant h6 -ClassName "recipe-editor-heading"
                    New-UDTextbox -Id "Ingredients" -Label "Ingredients (qty|unit|item per line)" -FullWidth -Multiline -Rows 8 -Value $ingredientsText
                    New-UDTextbox -Id "Steps" -Label "Steps (one per line)" -FullWidth -Multiline -Rows 8 -Value $stepsText
                }
            }

        } -OnSubmit {

            $Title = ($EventData.Title ?? "").Trim()
            if (-not $Title) {
                Show-UDToast -Message "Title is required." -Duration 3000
                return
            }

            $saveRecipe = @{
                RecipeId = $RecipeId
                Title = $Title
                Description = $EventData.Description ?? ""
                Notes = $EventData.Notes ?? ""
                Source = $EventData.Source ?? ""
                PrepTimeMin = ConvertTo-Int $EventData.PrepTimeMin
                CookTimeMin = ConvertTo-Int $EventData.CookTimeMin
                Servings = ConvertTo-Int $EventData.Servings
            }
            $recipeIdOut = Save-Recipe @saveRecipe

            Set-RecipeIngredientsFromText -RecipeId $recipeIdOut -Text ($EventData.Ingredients ?? "")
            Set-RecipeStepsFromText -RecipeId $recipeIdOut -Text ($EventData.Steps ?? "")
            Set-RecipeTagFromText -RecipeId $recipeIdOut -Text ($EventData.Tags ?? "")

            Hide-UDModal
            Show-UDToast -Message "Saved!" -Duration 2000

            foreach ($id in $SyncId) {
                if ($id) { Sync-UDElement -Id $id -ErrorAction SilentlyContinue }
            }
        }

    } -Footer {
        New-UDElement -Tag 'div' -Attributes @{ className = 'modal-actions' } -Content {
            
            # Delete button (left side, only when editing)
            if ($isEdit) {
                New-UDButton -Text "Delete Recipe" -Variant text -ClassName "modal-delete" -OnClick {
                    Show-UDModal -Header {
                        New-UDTypography -Text "Confirm Delete" -Variant h6
                    } -Content {
                        New-UDTypography -Text "Are you sure you want to delete this recipe? This action cannot be undone." -Variant body1
                        
                        New-UDElement -Tag 'div' -Attributes @{ className = 'modal-confirm-actions' } -Content {
                            New-UDButton -Text "Cancel" -Variant text -OnClick {
                                Hide-UDModal
                            }
                            New-UDButton -Text "Delete" -Color secondary -OnClick {
                                Remove-Recipe -RecipeId $RecipeId -ErrorAction Stop
                                Hide-UDModal
                                Show-UDToast -Message "Recipe deleted" -Duration 2000
                                Hide-UDModal
                                if ($DeleteRedirectUrl) {
                                    Invoke-UDRedirect -Url $DeleteRedirectUrl
                                }
                                else {
                                    foreach ($id in $SyncId) {
                                        if ($id) { Sync-UDElement -Id $id -ErrorAction SilentlyContinue }
                                    }
                                }
                            }
                        }
                    } -Persistent
                }
            }
            else {
                New-UDElement -Tag 'div' -Content {}
            }

            New-UDElement -Tag 'div' -Attributes @{ className = 'modal-actions-end' } -Content {
                New-UDButton -Text "Cancel" -Variant outlined -OnClick {
                    Hide-UDModal
                    foreach ($id in $SyncId) {
                        if ($id) { Sync-UDElement -Id $id -ErrorAction SilentlyContinue }
                    }
                }
                New-UDButton -Text "Save Recipe" -Variant contained -OnClick {
                    Invoke-UDForm -Id "recipeForm"
                }
            }
        }
    } -Persistent
}
