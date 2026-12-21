# Shared helpers for every script in this repo.
# Only Microsoft.Graph.Authentication is required, because all calls go through Invoke-MgGraphRequest.
Set-StrictMode -Version Latest
$script:GraphRoot = 'https://graph.microsoft.com/v1.0'

function Connect-IamLab {
    <# .SYNOPSIS Signs in with only the scopes a script needs. #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string[]]$Scopes)

    $context = Get-MgContext
    $missing = @($Scopes | Where-Object { -not $context -or $_ -notin $context.Scopes })
    if ($missing.Count -gt 0) {
        Connect-MgGraph -Scopes $Scopes -NoWelcome
    }
}

function Invoke-IamGraph {
    <# .SYNOPSIS Sends one request to Microsoft Graph v1.0. Path is relative, for example /groups. #>
    [CmdletBinding()]
    param(
        [ValidateSet('GET', 'POST', 'PATCH', 'DELETE')][string]$Method = 'GET',
        [Parameter(Mandatory)][string]$Path,
        [object]$Body
    )
    $request = @{ Method = $Method; Uri = "$script:GraphRoot$Path" }
    if ($PSBoundParameters.ContainsKey('Body')) {
        $request.Body = if ($Body -is [string]) { $Body } else { $Body | ConvertTo-Json -Depth 20 }
        $request.ContentType = 'application/json'
    }
    Invoke-MgGraphRequest @request
}

function Get-IamGraphCollection {
    <# .SYNOPSIS Reads every page of a Graph collection. #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Path)

    $uri = "$script:GraphRoot$Path"
    while ($uri) {
        $page = Invoke-MgGraphRequest -Method GET -Uri $uri
        foreach ($item in $page['value']) { $item }
        $uri = $page['@odata.nextLink']
    }
}

function Get-IamGroup {
    <# .SYNOPSIS Finds exactly one group by display name, or returns nothing. #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$DisplayName)

    $filter = [uri]::EscapeDataString("displayName eq '$($DisplayName.Replace("'", "''"))'")
    $found = @(Get-IamGraphCollection -Path "/groups?`$filter=$filter&`$select=id,displayName,isAssignableToRole")
    if ($found.Count -gt 1) { throw "More than one group is named '$DisplayName'. Names must be unique in this lab." }
    if ($found.Count -eq 1) { $found[0] }
}

Export-ModuleMember -Function Connect-IamLab, Invoke-IamGraph, Get-IamGraphCollection, Get-IamGroup
