<#
.SYNOPSIS
    Deploys the Conditional Access baseline from the JSON files in ../policies.
.DESCRIPTION
    New policies are always created in report only mode.
    Existing policies are matched by name and updated without touching their on or off state.
    The script refuses to run unless the break glass group exists and has at least two members.
.PARAMETER UsePilotGroup
    Targets SG-CA-Pilot in place of All users for the policies that cover everyone.
.PARAMETER SensitiveAppId
    Client ID of the app that CA008 protects. CA008 is skipped when this is not supplied.
.EXAMPLE
    ./Deploy-ConditionalAccess.ps1 -UsePilotGroup -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$UsePilotGroup,
    [guid]$SensitiveAppId
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'Policy.Read.All', 'Policy.ReadWrite.ConditionalAccess', 'Application.Read.All', 'Group.Read.All'

$breakGlass = Get-IamGroup -DisplayName 'SG-IAM-BreakGlass'
if (-not $breakGlass) { throw 'SG-IAM-BreakGlass was not found. Create it before deploying any policy.' }
$memberCount = @(Get-IamGraphCollection -Path "/groups/$($breakGlass.id)/members?`$select=id").Count
if ($memberCount -lt 2) { throw "SG-IAM-BreakGlass has $memberCount member(s). Two emergency accounts are required." }

$pilot = $null
if ($UsePilotGroup) {
    $pilot = Get-IamGroup -DisplayName 'SG-CA-Pilot'
    if (-not $pilot) { throw 'SG-CA-Pilot was not found.' }
}

$existing = @{}
foreach ($policy in Get-IamGraphCollection -Path '/identity/conditionalAccess/policies') {
    $existing[$policy.displayName] = $policy.id
}

foreach ($file in Get-ChildItem "$PSScriptRoot/../policies/*.json" | Sort-Object Name) {
    $json = Get-Content $file -Raw
    if ($json.Contains('{{SENSITIVE_APP_ID}}')) {
        if (-not $PSBoundParameters.ContainsKey('SensitiveAppId')) {
            Write-Warning "Skipped $($file.BaseName). Supply -SensitiveAppId to deploy it."
            continue
        }
        $json = $json.Replace('{{SENSITIVE_APP_ID}}', $SensitiveAppId.ToString())
    }
    $policy = $json.Replace('{{BREAKGLASS_GROUP_ID}}', $breakGlass.id) | ConvertFrom-Json -AsHashtable

    $users = $policy.conditions.users
    if ($users.ContainsKey('includeUsers') -and $users.includeUsers -contains 'All') {
        # Both lists are always sent, so moving from pilot to everyone clears the old target.
        $users.includeUsers = if ($pilot) { , @() } else { , @('All') }
        $users.includeGroups = if ($pilot) { , @($pilot.id) } else { , @() }
    }

    if ($existing.ContainsKey($policy.displayName)) {
        $policy.Remove('state')
        if ($PSCmdlet.ShouldProcess($policy.displayName, 'Update policy, keep current state')) {
            Invoke-IamGraph -Method PATCH -Path "/identity/conditionalAccess/policies/$($existing[$policy.displayName])" -Body $policy | Out-Null
        }
    }
    elseif ($PSCmdlet.ShouldProcess($policy.displayName, 'Create policy in report only mode')) {
        $policy.state = 'enabledForReportingButNotEnforced'
        Invoke-IamGraph -Method POST -Path '/identity/conditionalAccess/policies' -Body $policy | Out-Null
    }
}
