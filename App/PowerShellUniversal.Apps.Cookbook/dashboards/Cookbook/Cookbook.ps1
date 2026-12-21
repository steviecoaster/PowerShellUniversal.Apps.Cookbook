<#
.SYNOPSIS
Builds the PowerShell Universal cookbook app.

.DESCRIPTION
Combines the loaded cookbook pages and navigation into the Kitchen Library app.
This script is executed by New-UDCookbookApp.
#>
[CmdletBinding()]
Param()

begin {

}

end {
    $Navigation = New-UDList -Content {
        New-UDListItem -Label "Home" -Icon (New-UDIcon -Icon Home) -OnClick { Invoke-UDRedirect -Url '/home' }
        New-UDListItem -Label 'Browse' -Onclick { Invoke-UDRedirect -Url '/browse'}
    }

    $app = @{
        Title            = 'Kitchen Library'
        Pages            = @($homepage,$browse,$recipe,$print)
        Navigation       = $Navigation
        NavigationLayout = 'Temporary'
        Scripts          = @('/cookbook-assets/register-pwa.js')
    }

    New-UDApp @app

}