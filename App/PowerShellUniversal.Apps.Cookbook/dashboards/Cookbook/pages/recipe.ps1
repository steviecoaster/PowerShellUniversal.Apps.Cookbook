<#
.SYNOPSIS
Defines the recipe details page.

.DESCRIPTION
Displays a recipe, its image, ingredients, directions, and notes, with edit and
print actions. New-UDCookbookApp loads this page when building the app.
#>
 $recipe = New-UDPage -Name "Recipe" -Url "/recipe/:id" -Content {

    # Route param :id becomes $id
    $recipeId = [int]$id

    $styles = Import-PowerShellDataFile -Path (Join-Path (Get-Module 'PowerShellUniversal.Apps.Cookbook').ModuleBase 'dashboards/Cookbook/styles.psd1')
    New-UDHtml -Markup "<style>$($styles.App)</style>"

        New-UDElement -Tag "div" -Attributes @{ className = "page-wrap" } -Content {

            # Top bar
            New-UDStack -Direction row -JustifyContent space-between -AlignItems center -Content {

                New-UDStack -Direction column -Spacing 0 -Content {
                    New-UDTypography -Text "Recipe" -Variant overline -ClassName "eyebrow"
                    New-UDTypography -Text "Details" -Variant h4 -ClassName "title"
                }

                New-UDStack -Direction row -Spacing 1 -Content {

                    New-UDButton -Text "Back to Browse" -ClassName "btn-ghost" -OnClick {
                        Invoke-UDRedirect -Url "/browse"
                    }

                    New-UDButton -Text "Print" -ClassName "btn-ghost" -OnClick {
                        Invoke-UDRedirect -Url "/print/$recipeId"
                    }

                    New-UDButton -Text "Edit" -ClassName "btn-primary" -OnClick {
                        Show-RecipeModal -RecipeId $recipeId -SyncId @("recipeView") -DeleteRedirectUrl '/browse'
                    }
                }

            }

            New-UDHtml -Markup "<div class='space-16'></div>"

            # Main content is dynamic so edit modal can refresh the page
            New-UDDynamic -Id "recipeView" -Content {

                $recipeRow = Get-RecipeById -RecipeId $recipeId

                if (-not $recipeRow) {
                    New-UDAlert -Severity error -Text "Recipe not found."
                    return
                }

                $ingredients = Get-RecipeIngredient -RecipeId $recipeId
                $steps = Get-RecipeStep -RecipeId $recipeId
                $tags = Get-RecipeTag -RecipeId $recipeId
                $imgPath = Get-RecipeImagePath -RecipeId $recipeId

                # Hero card
                New-UDElement -Tag "div" -Attributes @{ className = "hero" } -Content {

                    if ($imgPath) {
                        New-UDImage -Path $imgPath -ClassName "recipe-image" -Attributes @{ alt = $recipeRow.Title }
                    }
                    else {
                        New-UDElement -Tag "div" -Attributes @{ className = "recipe-image-placeholder" } -Content { }
                    }

                    New-UDElement -Tag "div" -Attributes @{ className = "recipe-summary" } -Content {

                        New-UDTypography -Text $recipeRow.Title -Variant h4 -ClassName "recipe-title"

                        if ($recipeRow.Description) {
                            New-UDTypography -Text $recipeRow.Description -Variant body1 -ClassName "recipe-description"
                        }

                        # Meta pills
                        New-UDElement -Tag "div" -Content {

                            if ($recipeRow.PrepTimeMin -gt 0) { New-UDHtml -Markup "<span class='pill'>Prep: $($recipeRow.PrepTimeMin)m</span>" }
                            if ($recipeRow.CookTimeMin -gt 0) { New-UDHtml -Markup "<span class='pill'>Cook: $($recipeRow.CookTimeMin)m</span>" }
                            if ($recipeRow.Servings -gt 0) { New-UDHtml -Markup "<span class='pill'>Serves: $($recipeRow.Servings)</span>" }
                            if ($recipeRow.Source) { New-UDHtml -Markup "<span class='pill'>Source: $([System.Web.HttpUtility]::HtmlEncode($recipeRow.Source))</span>" }
                        }

                        # Tag pills
                        if ($tags) {
                            New-UDElement -Tag "div" -Content {
                                foreach ($t in @($tags)) {
                                    New-UDHtml -Markup "<span class='pill'>$([System.Web.HttpUtility]::HtmlEncode($t.Name))</span>"
                                }
                            }
                        }
                    }
                }

                New-UDHtml -Markup "<div class='space-16'></div>"

                # Two-column content cards
                New-UDGrid -Container -Spacing 2 -Content {

                    # Ingredients
                    New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 5 -Content {

                        New-UDCard -ClassName "card" -Content {

                            New-UDTypography -Text "Ingredients" -Variant h6 -ClassName "section-title"

                            if (-not $ingredients) {
                                New-UDTypography -Text "No ingredients saved." -Variant body2 -ClassName "muted"
                            }
                            else {
                                $li = foreach ($ing in @($ingredients)) {
                                    $q = ($ing.Quantity ?? "").Trim()
                                    $u = ($ing.Unit ?? "").Trim()
                                    $i = ($ing.Item ?? "").Trim()

                                    $line = if ($q -and $u) { "$q $u $i" }
                                    elseif ($q) { "$q $i" }
                                    elseif ($u) { "$u $i" }
                                    else { "$i" }

                                    "<li>$([System.Web.HttpUtility]::HtmlEncode($line))</li>"
                                }

                                New-UDHtml -Markup ("<ul class='ingredients'>" + ($li -join "") + "</ul>")
                            }
                        }
                    }

                    # Steps
                    New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 7 -Content {

                        New-UDCard -ClassName "card" -Content {

                            New-UDTypography -Text "Directions" -Variant h6 -ClassName "section-title"

                            if (-not $steps) {
                                New-UDTypography -Text "No steps saved." -Variant body2 -ClassName "muted"
                            }
                            else {
                                $li = foreach ($st in @($steps)) {
                                    $s = ($st.Instruction ?? "").Trim()
                                    "<li>$([System.Web.HttpUtility]::HtmlEncode($s))</li>"
                                }

                                New-UDHtml -Markup ("<ol class='steps'>" + ($li -join "") + "</ol>")
                            }
                        }
                    }
                }

                # Notes
                if ($recipeRow.Notes) {
                    New-UDHtml -Markup "<div class='space-16'></div>"

                    New-UDCard -ClassName "card" -Content {
                        New-UDTypography -Text "Notes" -Variant h6 -ClassName "section-title"

                        New-UDTypography -Text $recipeRow.Notes -Variant body1 -ClassName "recipe-description"
                    }
                }
            }
        }
}
