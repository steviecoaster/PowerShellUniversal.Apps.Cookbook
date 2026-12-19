function Set-RecipeTagFromText {
    <#
    .SYNOPSIS
    Replaces a recipe's tag assignments from text.

    .DESCRIPTION
    Parses comma-separated tag names, creates missing tags, and replaces the
    recipe's existing tag assignments. Empty text clears the assignments.

    .PARAMETER RecipeId
    Identifier of the recipe to update.

    .PARAMETER Text
    Comma-separated tag names.

    .EXAMPLE
    $params = @{ RecipeId = 42; Text = 'dinner, pasta' }
    Set-RecipeTagFromText @params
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
    
    $tags = ConvertFrom-TagText -Text $Text

    Invoke-RecipeDbQuery -Query "DELETE FROM RecipeTags WHERE RecipeId = $RecipeId;" | Out-Null

    foreach ($tag in $tags) {
        $safeTag = ConvertTo-SqlSafe $tag

        Invoke-RecipeDbQuery -Query @"
INSERT OR IGNORE INTO Tags (Name) VALUES ('$safeTag');
INSERT OR IGNORE INTO RecipeTags (RecipeId, TagId)
SELECT $RecipeId, TagId FROM Tags WHERE Name='$safeTag';
"@ | Out-Null
    }
}
