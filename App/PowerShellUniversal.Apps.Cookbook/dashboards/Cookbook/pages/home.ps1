<#
.SYNOPSIS
Defines the cookbook home page.

.DESCRIPTION
Provides recipe search, quick actions, favorites, recent recipes, and categories.
New-UDCookbookApp loads this page when building the app.
#>
$homepage = New-UDPage -Name "Home" -Url '/home' -Content {

    Start-Cookbook
    
    $styles = Import-PowerShellDataFile -Path (Join-Path (Get-Module 'PowerShellUniversal.Apps.Cookbook').ModuleBase 'dashboards/Cookbook/styles.psd1')
    New-UDHtml -Markup "<style>$($styles.App)</style>"

        # ✅ Real wrapper so background contains components (NO dead space issue)
        New-UDElement -Tag "div" -Attributes @{ className = "home-wrap" } -Content {

            # Everything refreshes cleanly via this single Dynamic
            New-UDDynamic -Id "home" -Content {

                # -----------------------------
                # Data
                # -----------------------------
                $stats = Get-RecipeStat

                $favorites = Get-FavoriteRecipe -Limit 5

                $recent = Get-RecentRecipe -Limit 5

                $topTags = Get-Tag

                # -----------------------------
                # HERO CARD
                # -----------------------------
                New-UDCard -ClassName "card home-intro" -Content {

                    New-UDGrid -Container -Spacing 2 -Content {

                        # Left: title + pills
                        New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 7 -Content {
                            New-UDTypography -Text "Kitchen Library" -Variant h4 -ClassName "title"
                            New-UDTypography -Text "Your recipes, ready when you are." -Variant body2 -ClassName "subtitle"

                            New-UDHtml -Markup "<div class='space-10'></div>"

                            New-UDStack -Direction row -Spacing 1 -Content {
                                New-UDHtml -Markup "<span class='pill'>$($stats.RecipeCount) recipes</span>"
                                New-UDHtml -Markup "<span class='pill'>$($stats.FavoriteCount) favorites</span>"
                                New-UDHtml -Markup "<span class='pill'>$($stats.TagCount) categories</span>"
                            }
                        }

                        # Right: search + actions
                        New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 5 -Content {

                            New-UDStack -Direction column -Spacing 1 -Content {

                                New-UDStack -Direction row -Spacing 1 -Content {
                                    New-UDTextbox -Id "homeSearch" -Placeholder "Search recipes…" -FullWidth
                                    New-UDButton -Text "Search" -ClassName "btn-primary" -OnClick {
                                        $search = (Get-UDElement -Id "homeSearch").Value
                                        if (-not $search) { $search = "" }
                                        $q = [System.Web.HttpUtility]::UrlEncode($search)
                                        Invoke-UDRedirect -Url "/browse?q=$q"
                                    }
                                }

                                New-UDStack -Direction row -Spacing 1 -Content {

                                    # ✅ Add = Modal
                                    New-UDButton -Text "Add Recipe" -ClassName "btn-primary" -OnClick {
                                        Show-RecipeModal -SyncId @("home")
                                    }

                                    New-UDButton -Text "Import Recipe" -ClassName "btn-ghost" -OnClick {
                                        Show-RecipeImportModal -SyncId @("home")
                                    }

                                    New-UDButton -Text "Browse" -ClassName "btn-ghost" -OnClick {
                                        Invoke-UDRedirect -Url "/browse"
                                    }

                                    New-UDButton -Text "Random" -ClassName "btn-ghost" -OnClick {
                                        $random = Invoke-RecipeDbQuery -Query "SELECT RecipeId FROM Recipes ORDER BY RANDOM() LIMIT 1;"
                                        if ($random) {
                                            Invoke-UDRedirect -Url "/recipe/$($random.RecipeId)"
                                        }
                                        else {
                                            Show-UDToast -Message "No recipes yet — add one first!" -Duration 4000
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                New-UDHtml -Markup "<div class='space-14'></div>"

                # -----------------------------
                # MAIN GRID
                # -----------------------------
                New-UDGrid -Container -Spacing 2 -Content {

                    # FAVORITES
                    New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 6 -Content {
                        New-UDCard -ClassName "card" -Content {

                            New-UDTypography -Text "Favorites" -Variant body2 -ClassName "section-label"
                            New-UDTypography -Text "Your go-to recipes" -Variant h6 -ClassName "section-title"
                            New-UDHtml -Markup "<div class='space-10'></div>"

                            if (-not $favorites) {
                                New-UDTypography -Text "No favorites yet — click ☆ on a recipe to pin it here." -Variant body2 -ClassName "subtitle"
                            }
                            else {
                                New-UDStack -Direction column -Spacing 1 -Content {
                                    foreach ($f in @($favorites)) {
                                        New-UDCard -ClassName "mini" -Content {

                                            New-UDStack -Direction row -JustifyContent space-between -AlignItems center -Content {

                                                New-UDLink -Text $f.Title -Url "/cookbook/recipe/$($f.RecipeId)" -ClassName "link"

                                                New-UDButton -Text "★" -Variant text -ClassName "icon-btn" -OnClick {
                                                    Set-RecipeFavorite -RecipeId $f.RecipeId -IsFavorite:$false
                                                    Sync-UDElement -Id "home"
                                                    Show-UDToast -Message "Removed from favorites" -Duration 2000
                                                }
                                            }

                                            New-UDTypography -Text ("Prep {0}m • Cook {1}m • Serves {2}" -f $f.PrepTimeMin, $f.CookTimeMin, $f.Servings) -Variant body2 -ClassName "subtitle"
                                        }
                                    }
                                }
                            }
                        }
                    }

                    # RECENT
                    New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 6 -Content {
                        New-UDCard -ClassName "card" -Content {

                            New-UDTypography -Text "Recent" -Variant body2 -ClassName "section-label"
                            New-UDTypography -Text "Recently updated" -Variant h6 -ClassName "section-title"
                            New-UDHtml -Markup "<div class='space-10'></div>"

                            if (-not $recent) {
                                New-UDTypography -Text "No recipes yet — click Add to make your first one." -Variant body2 -ClassName "subtitle"
                            }
                            else {
                                New-UDStack -Direction column -Spacing 1 -Content {
                                    foreach ($r in @($recent)) {
                                        $star = if ([int]$r.IsFavorite -eq 1) { "★" } else { "☆" }

                                        New-UDCard -ClassName "mini" -Content {

                                            New-UDStack -Direction row -JustifyContent space-between -AlignItems center -Content {

                                                New-UDLink -Text $r.Title -Url "/cookbook/recipe/$($r.RecipeId)" -ClassName "link"

                                                New-UDStack -Direction row -Spacing 1 -AlignItems center -Content {

                                                    # ✅ Favorite toggle (refresh home)
                                                    New-UDButton -Text $star -Variant text -ClassName "icon-btn" -OnClick {
                                                        Switch-RecipeFavorite -RecipeId $r.RecipeId
                                                        Sync-UDElement -Id "home"
                                                    }

                                                    # ✅ Edit = modal (still simple)
                                                    New-UDButton -Text "Edit" -Variant text -ClassName "icon-btn" -OnClick {
                                                        Show-RecipeModal -RecipeId $r.RecipeId -SyncId @("home")
                                                    }
                                                }
                                            }

                                            New-UDTypography -Text ("Prep {0}m • Cook {1}m • Serves {2}" -f $r.PrepTimeMin, $r.CookTimeMin, $r.Servings) -Variant body2 -ClassName "subtitle"
                                        }
                                    }
                                }
                            }
                        }
                    }

                    # TAGS (FULL WIDTH)
                    New-UDGrid -Item -ExtraSmallSize 12 -MediumSize 12 -Content {
                        New-UDCard -ClassName "card" -Content {

                            New-UDTypography -Text "Tags" -Variant body2 -ClassName "section-label"
                            New-UDTypography -Text "Browse by category" -Variant h6 -ClassName "section-title"
                            New-UDHtml -Markup "<div class='space-10'></div>"

                            if (-not $topTags) {
                                New-UDTypography -Text "No tags yet — add tags when saving recipes." -Variant body2 -ClassName "subtitle"
                            }
                            else {
                                New-UDStack -Direction row -Spacing 1 -Content {
                                    foreach ($t in @($topTags)) {
                                        $name = $t.Name
                                        $count = [int]($t.RecipeCount ?? 0)
                                        New-UDButton -Text "$name ($count)" -Variant outlined -ClassName "tag-button" -OnClick {
                                            Invoke-UDRedirect -Url "/browse?tag=$([uri]::EscapeDataString($name))"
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
