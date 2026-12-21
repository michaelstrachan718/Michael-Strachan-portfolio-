<#
.SYNOPSIS
    Lists every directory role assignment and flags standing access that should be eligible in PIM.
.EXAMPLE
    ./Get-PrivilegedAccessReport.ps1 -OutputPath ./privileged-access.csv
#>
[CmdletBinding()]
param([string]$OutputPath)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'RoleManagement.Read.Directory', 'Directory.Read.All'

$readOnlyRoles = 'Security Reader', 'Global Reader', 'Reports Reader', 'Directory Readers', 'Message Center Reader'
$breakGlassIds = @()
$breakGlass = Get-IamGroup -DisplayName 'SG-IAM-BreakGlass'
if ($breakGlass) { $breakGlassIds = @(Get-IamGraphCollection -Path "/groups/$($breakGlass.id)/members?`$select=id" | ForEach-Object { $_.id }) }

$roleNames = @{}
foreach ($definition in Get-IamGraphCollection -Path '/roleManagement/directory/roleDefinitions?$select=id,displayName') {
    $roleNames[$definition.id] = $definition.displayName
}

$sources = @{
    Active   = '/roleManagement/directory/roleAssignmentScheduleInstances?$expand=principal'
    Eligible = '/roleManagement/directory/roleEligibilityScheduleInstances?$expand=principal'
}
$report = foreach ($access in $sources.Keys) {
    foreach ($item in Get-IamGraphCollection -Path $sources[$access]) {
        $roleName = $roleNames[$item.roleDefinitionId]
        $standing = $access -eq 'Active' -and $item['assignmentType'] -eq 'Assigned'
        $finding = if ($standing -and $item.principalId -in $breakGlassIds) { 'Expected: emergency access' }
            elseif ($standing -and $roleName -in $readOnlyRoles) { 'Accepted: read only role' }
            elseif ($standing) { 'FINDING: move to eligible' }
            elseif ($access -eq 'Eligible' -and -not $item.endDateTime) { 'FINDING: eligibility has no end date' }
            else { 'OK' }
        [pscustomobject]@{
            Role      = $roleName
            Principal = $item.principal.displayName
            Access    = if ($access -eq 'Active' -and -not $standing) { 'Activated through PIM' } else { $access }
            Ends      = $item.endDateTime
            Finding   = $finding
        }
    }
}
$report = $report | Sort-Object Finding, Role, Principal
if ($OutputPath) { $report | Export-Csv $OutputPath -NoTypeInformation }
$report
