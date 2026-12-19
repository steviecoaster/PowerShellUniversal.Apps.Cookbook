function ConvertTo-IngredientText {
    <#
    .SYNOPSIS
    Formats ingredient objects as editable text.

    .DESCRIPTION
    Combines each ingredient's quantity, unit, and item into a separate line.

    .PARAMETER Ingredients
    Ingredient objects containing Quantity, Unit, and Item properties.

    .EXAMPLE
    $params = @{ Ingredients = @(@{ Quantity = '1'; Unit = 'cup'; Item = 'flour' }) }
    ConvertTo-IngredientText @params
    #>
    [CmdletBinding()]
    param(
        [Parameter()]
        [array]$Ingredients
    )

    if (-not $Ingredients) { return "" }

    $lines = foreach ($i in @($Ingredients)) {

        $q = ($i.Quantity ?? "").Trim()
        $u = ($i.Unit ?? "").Trim()
        $item = ($i.Item ?? "").Trim()

        if ($q -and $u) {
            "$q $u $item".Trim()
        }
        elseif ($q) {
            "$q $item".Trim()
        }
        elseif ($u) {
            "$u $item".Trim()
        }
        else {
            "$item".Trim()
        }
    }

    ($lines -join "`n")
}
