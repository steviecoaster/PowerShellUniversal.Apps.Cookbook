function Set-RecipeIngredientsFromText {
    <#
    .SYNOPSIS
    Replaces a recipe's ingredients from text.

    .DESCRIPTION
    Parses one ingredient per line and replaces the recipe's existing ingredient
    records. Empty text clears the ingredients.

    .PARAMETER RecipeId
    Identifier of the recipe to update.

    .PARAMETER Text
    Ingredient text containing one ingredient per line.

    .EXAMPLE
    $params = @{ RecipeId = 42; Text = '1 cup flour' }
    Set-RecipeIngredientsFromText @params
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [int]$RecipeId,

        [Parameter()]
        [string]$Text
    )

    $RecipeId = [int]$RecipeId
    
    if ($RecipeId -le 0) {
        throw "Invalid RecipeId: $RecipeId" 
    }

    $ingredients = ConvertFrom-IngredientText -Text $Text

    $query = [System.Text.StringBuilder]::new()
    [void]$query.AppendLine('.bail on')
    [void]$query.AppendLine('BEGIN;')
    [void]$query.AppendLine("DELETE FROM Ingredients WHERE RecipeId = $RecipeId;")

    $i = 0
    foreach ($ing in @($ingredients)) {

        $qty = ConvertTo-SqlSafe $ing.Quantity
        $unit = ConvertTo-SqlSafe $ing.Unit
        $item = ConvertTo-SqlSafe $ing.Item

        if (-not $item) { continue }

        [void]$query.AppendLine("INSERT INTO Ingredients (RecipeId, Item, Quantity, Unit, SortOrder) VALUES ($RecipeId, '$item', '$qty', '$unit', $i);")

        $i++
    }

    [void]$query.AppendLine('COMMIT;')
    Invoke-RecipeDbQuery -Query $query.ToString() | Out-Null
}
