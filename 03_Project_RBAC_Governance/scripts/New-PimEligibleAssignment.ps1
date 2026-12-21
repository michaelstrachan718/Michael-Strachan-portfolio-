<#
.SYNOPSIS
    Makes each group in config/pim-role-settings.json eligible for its role, with an end date.
.EXAMPLE
    ./New-PimEligibleAssignment.ps1 -Justification 'CHG0001 initial rollout' -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Justification,
    [string]$ConfigPath = "$PSScriptRoot/../config/pim-role-settings.json"
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'RoleEligibilitySchedule.ReadWrite.Directory', 'Group.Read.All'

$config = Get-Content $ConfigPath -Raw | ConvertFrom-Json
$current = @(Get-IamGraphCollection -Path '/roleManagement/directory/roleEligibilityScheduleInstances')

foreach ($role in $config.roles) {
    $group = Get-IamGroup -DisplayName $role.eligibleGroup
    if (-not $group) { throw "Group '$($role.eligibleGroup)' was not found." }
    if (-not $group.isAssignableToRole) { throw "Group '$($role.eligibleGroup)' was not created as role assignable." }

    if ($current | Where-Object { $_.principalId -eq $group.id -and $_.roleDefinitionId -eq $role.templateId }) {
        Write-Verbose "$($role.eligibleGroup) is already eligible for $($role.name)."
        continue
    }
    if ($PSCmdlet.ShouldProcess($role.eligibleGroup, "Make eligible for $($role.name) for $($config.eligibilityDuration)")) {
        Invoke-IamGraph -Method POST -Path '/roleManagement/directory/roleEligibilityScheduleRequests' -Body @{
            action           = 'adminAssign'
            justification    = $Justification
            roleDefinitionId = $role.templateId
            directoryScopeId = '/'
            principalId      = $group.id
            scheduleInfo     = @{
                startDateTime = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
                expiration    = @{ type = 'afterDuration'; duration = $config.eligibilityDuration }
            }
        } | Out-Null
    }
}
