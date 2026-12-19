function Set-RecipeStepsFromText {
    <#
    .SYNOPSIS
    Replaces a recipe's directions from text.

    .DESCRIPTION
    Saves each nonempty line as an ordered step, replacing existing steps.
    Empty text clears the directions.

    .PARAMETER RecipeId
    Identifier of the recipe to update.

    .PARAMETER Text
    Direction text containing one step per line.

    .EXAMPLE
    $params = @{ RecipeId = 42; Text = 'Mix the ingredients' }
    Set-RecipeStepsFromText @params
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

    $steps = ConvertFrom-StepText -Text $Text

    Invoke-RecipeDbQuery -Query "DELETE FROM Steps WHERE RecipeId = $RecipeId;" | Out-Null

    $s = 0
    foreach ($step in $steps) {
        $instruction = ConvertTo-SqlSafe $step
        if (-not $instruction) { continue }

        Invoke-RecipeDbQuery -Query @"
INSERT INTO Steps (RecipeId, Instruction, SortOrder)
VALUES ($RecipeId, '$instruction', $s);
"@ | Out-Null

        $s++
    }
}
