<#
.SYNOPSIS
Defines the print-friendly recipe page.

.DESCRIPTION
Displays a recipe and its directions in a print layout. New-UDCookbookApp loads
this page when building the app.
#>
$print = New-UDPage -Name "Print" -Url "/print/:id" -Blank -Content {

    $recipeId = [int]$id

    $recipe = Get-RecipeById -RecipeId $recipeId
    if (-not $recipe) {
        New-UDTypography -Text "Recipe not found." -Variant h5
        return
    }

    $ingredients = Get-RecipeIngredient -RecipeId $recipeId
    $steps       = Get-RecipeStep -RecipeId $recipeId

    $styles = Import-PowerShellDataFile -Path (Join-Path (Get-Module 'PowerShellUniversal.Apps.Cookbook').ModuleBase 'dashboards/Cookbook/styles.psd1')
    New-UDHtml -Markup "<style>$($styles.Print)</style>"

        New-UDElement -Tag "div" -Attributes @{ className = "print-wrap" } -Content {

            # Top action buttons (screen only)
            New-UDElement -Tag "div" -Attributes @{ className = "top-actions" } -Content {

                New-UDButton -Text "Back" -Variant outlined -OnClick {
                    Invoke-UDRedirect -Url "/recipe/$recipeId"
                }

                New-UDButton -Text "Print" -OnClick {
                    Invoke-UDJavaScript -JavaScript "window.print();"
                }
            }

            # Title
            New-UDHtml -Markup "<h1>$([System.Web.HttpUtility]::HtmlEncode($recipe.Title))</h1>"

            # Meta line
            $meta = @()
            if ($recipe.PrepTimeMin -gt 0) { $meta += "Prep: $($recipe.PrepTimeMin)m" }
            if ($recipe.CookTimeMin -gt 0) { $meta += "Cook: $($recipe.CookTimeMin)m" }
            if ($recipe.Servings -gt 0)    { $meta += "Serves: $($recipe.Servings)" }
            if ($recipe.Source)            { $meta += "Source: $($recipe.Source)" }

            if ($meta.Count -gt 0) {
                New-UDHtml -Markup "<div class='meta'>$([System.Web.HttpUtility]::HtmlEncode(($meta -join '  •  ')))</div>"
            }

            if ($recipe.Description) {
                New-UDHtml -Markup "<div class='meta'>$([System.Web.HttpUtility]::HtmlEncode($recipe.Description))</div>"
            }

            # Ingredients
            New-UDHtml -Markup "<div class='section-title'>Ingredients</div>"

            if (-not $ingredients) {
                New-UDHtml -Markup "<div class='meta'>No ingredients saved.</div>"
            }
            else {
                $li = foreach ($ing in @($ingredients)) {
                    $q = ($ing.Quantity ?? "").Trim()
                    $u = ($ing.Unit ?? "").Trim()
                    $i = ($ing.Item ?? "").Trim()

                    $line = if ($q -and $u) { "$q $u $i" }
                            elseif ($q)     { "$q $i" }
                            elseif ($u)     { "$u $i" }
                            else            { "$i" }

                    "<li>$([System.Web.HttpUtility]::HtmlEncode($line))</li>"
                }

                New-UDHtml -Markup ("<ul class='ingredients'>" + ($li -join "") + "</ul>")
            }

            # Directions
            New-UDHtml -Markup "<div class='section-title'>Directions</div>"

            if (-not $steps) {
                New-UDHtml -Markup "<div class='meta'>No steps saved.</div>"
            }
            else {
                $li = foreach ($st in @($steps)) {
                    $s = ($st.Instruction ?? "").Trim()
                    "<li>$([System.Web.HttpUtility]::HtmlEncode($s))</li>"
                }

                New-UDHtml -Markup ("<ol class='steps'>" + ($li -join "") + "</ol>")
            }

            if ($recipe.Notes) {
                New-UDHtml -Markup "<div class='section-title'>Notes</div>"
                New-UDHtml -Markup "<div class='meta'>$([System.Web.HttpUtility]::HtmlEncode($recipe.Notes))</div>"
            }

            # Optional auto-print:
            # New-UDHtml -Markup "<script>setTimeout(() => window.print(), 250);</script>"
        }
}
