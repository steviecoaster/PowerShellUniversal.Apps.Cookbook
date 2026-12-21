<#
.SYNOPSIS
Defines the cookbook browse page.

.DESCRIPTION
Displays recipes with search, category, and favorite filters. New-UDCookbookApp
loads this page when building the app.
#>
$browse = New-UDPage -Name "Browse" -Url "/browse" -Content {

    # QueryString is available in PSU Pages
    if (-not $Query) { $Query = @{} }

    $tagFilter = $Query["tag"]
    $search = $Query["q"]
    $favOnly = ($Query["fav"] -eq "1")


    $styles = Import-PowerShellDataFile -Path (Join-Path (Get-Module 'PowerShellUniversal.Apps.Cookbook').ModuleBase 'dashboards/Cookbook/styles.psd1')
    New-UDHtml -Markup "<style>$($styles.App)</style>"

        New-UDElement -Tag "div" -Attributes @{ className = "page-wrap" } -Content {

            # Header Row
            New-UDStack -Direction row -JustifyContent space-between -AlignItems center -Content {

                New-UDStack -Direction column -Spacing 0 -Content {
                    New-UDTypography -Text "Browse" -Variant overline -ClassName "eyebrow"

                    $title = if ($tagFilter) { "Category: $tagFilter" }
                    elseif ($favOnly) { "Favorites" }
                    else { "All Recipes" }

                    New-UDTypography -Text $title -Variant h4 -ClassName "title"

                    if ($search) {
                        New-UDTypography -Text "Search: $search" -Variant body2 -ClassName "muted"
                    }
                }

                New-UDStack -Direction row -Spacing 1 -Content {
                    New-UDButton -Text "Back" -ClassName "btn-ghost" -OnClick { Invoke-UDRedirect -Url "/" }
                    New-UDButton -Text "Add Recipe" -ClassName "btn-primary" -OnClick {
                        Show-RecipeModal -RecipeId 0 -SyncId @("recipeCards", "tagChips")
                    }
                    New-UDButton -Text "Import Recipe" -ClassName "btn-ghost" -OnClick {
                        Show-RecipeImportModal -SyncId @("recipeCards", "tagChips")
                    }
                }
            }

            New-UDHtml -Markup "<div class='space-14'></div>"

            # Search Bar + Favorites Toggle
            New-UDStack -Direction row -Spacing 1 -AlignItems center -Content {

                New-UDTextbox -Id "browseSearchBox" -Placeholder "Search recipes..." -FullWidth -Value ($search ?? "")

                New-UDButton -Text "Search" -ClassName "btn-primary" -OnClick {
                    $q = (Get-UDElement -Id "browseSearchBox").value
                    $url = Get-BrowseUrl -Tag $tagFilter -Q $q -Fav $favOnly
                    Invoke-UDRedirect -Url $url
                }

                # Favorites toggle
                New-UDButton -Text ($favOnly ? "★ Favorites" : "☆ Favorites") -ClassName ($favOnly ? "fav-toggle-on" : "fav-toggle") -OnClick {
                    $newFav = -not $favOnly
                    $q = (Get-UDElement -Id "browseSearchBox").value
                    $url = Get-BrowseUrl -Tag $tagFilter -Q $q -Fav $newFav
                    Invoke-UDRedirect -Url $url
                }

                if ($search -or $tagFilter -or $favOnly) {
                    New-UDButton -Text "Clear" -ClassName "btn-ghost" -OnClick {
                        Invoke-UDRedirect -Url "/browse"
                    }
                }
            }

            New-UDHtml -Markup "<div class='space-16'></div>"

            # Categories / Tag Chips
            New-UDDynamic -Id "tagChips" -Content {

                $tags = Get-Tag -Limit 40

                New-UDTypography -Text "Categories" -Variant h6 -ClassName "section-title"

                if (-not $tags) {
                    New-UDTypography -Text "No categories yet — add tags when saving recipes." -Variant body2 -ClassName "muted"
                }
                else {
                    New-UDStack -Direction row -Spacing 1 -Content {

                        if ($tagFilter) {
                            New-UDChip -Label "All" -OnClick {
                                $url = Get-BrowseUrl -Tag $null -Q $search -Fav $favOnly
                                Invoke-UDRedirect -Url $url
                            }
                        }

                        foreach ($t in @($tags)) {
                            $name = $t.Name
                            $count = [int]($t.RecipeCount ?? 0)

                            $selected = ($tagFilter -and $tagFilter -eq $name)

                            New-UDChip -Label "$name ($count)" -Variant ($selected ? "default" : "outlined") -Color ($selected ? "primary" : "default") -OnClick {
                                $url = Get-BrowseUrl -Tag $name -Q $search -Fav $favOnly
                                Invoke-UDRedirect -Url $url
                            }
                        }
                    }
                }
            }

            New-UDHtml -Markup "<div class='space-16'></div>"

            # Recipe Cards
            New-UDDynamic -Id "recipeCards" -Content {

                $recipes = if ($tagFilter) {
                    Get-RecipeByTag -TagName $tagFilter
                }
                elseif ($search) {
                    Get-Recipe -Search $search -FavoriteOnly:($favOnly)
                }
                else {
                    Get-Recipe -FavoriteOnly:($favOnly)
                }

                if (-not $recipes) {
                    New-UDCard -ClassName "mini-card" -Content {
                        New-UDElement -Tag "div" -Attributes @{ className = "recipe-card-content" } -Content {
                            New-UDTypography -Text "No recipes found." -Variant h6 -ClassName "section-title"
                            New-UDTypography -Text "Try another search, change filters, or add a recipe." -Variant body2 -ClassName "muted"
                        }
                    }
                    return
                }

                New-UDGrid -Container -Spacing 2 -Content {

                    foreach ($r in @($recipes)) {

                        $rid = [int]$r.RecipeId
                        $isFav = ([int]($r.IsFavorite ?? 0)) -eq 1

                        New-UDGrid -Item -ExtraSmallSize 12 -SmallSize 6 -MediumSize 4 -LargeSize 3 -Content {

                            New-UDElement -Tag "div" -Content {

                                New-UDCard -ClassName "mini-card" -Content {

                                    $imgPath = Get-RecipeImagePath -RecipeId $rid
                                    if ($imgPath) {
                                        New-UDImage -Path $imgPath -ClassName "card-img" -Attributes @{ alt = $r.Title }
                                    }
                                    else {
                                        New-UDElement -Tag "div" -Attributes @{ className = "card-img-placeholder" } -Content { }
                                    }

                                    New-UDElement -Tag "div" -Attributes @{ className = "recipe-card-content" } -Content {

                                        New-UDTypography -Text $r.Title -Variant h6 -ClassName "section-title"

                                        if ($r.Description) {
                                            New-UDTypography -Text $r.Description -Variant body2 -ClassName "recipe-description"
                                        }

                                        New-UDElement -Tag "div" -Attributes @{ className = "statline" } -Content {

                                            if (($r.PrepTimeMin ?? 0) -gt 0) {
                                                New-UDHtml -Markup "<span class='statpill'>Prep $($r.PrepTimeMin)m</span>"
                                            }
                                            if (($r.CookTimeMin ?? 0) -gt 0) {
                                                New-UDHtml -Markup "<span class='statpill'>Cook $($r.CookTimeMin)m</span>"
                                            }
                                            if (($r.Servings ?? 0) -gt 0) {
                                                New-UDHtml -Markup "<span class='statpill'>Serves $($r.Servings)</span>"
                                            }
                                        }

                                        New-UDHtml -Markup "<div class='space-10'></div>"

                                        New-UDStack -Direction row -JustifyContent space-between -AlignItems center -Content {

                                            New-UDButton -Text "View" -ClassName "btn-ghost" -OnClick {
                                                Invoke-UDRedirect -Url "/recipe/$rid"
                                            }

                                            New-UDStack -Direction row -Spacing 1 -Content {

                                                New-UDButton -Text "Edit" -ClassName "btn-ghost" -OnClick {
                                                    Show-RecipeModal -RecipeId $rid -SyncId @("recipeCards", "tagChips")
                                                }

                                                New-UDButton -Text ($isFav ? "★" : "☆") -Variant text -OnClick {
                                                    Set-RecipeFavorite -RecipeId $rid -IsFavorite (-not $isFav)
                                                    Sync-UDElement -Id "recipeCards"
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
}
