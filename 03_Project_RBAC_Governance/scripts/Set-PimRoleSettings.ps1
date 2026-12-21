<#
.SYNOPSIS
    Applies activation rules to each role in config/pim-role-settings.json.
.DESCRIPTION
    Sets the maximum activation time, requires MFA, a justification and a ticket number,
    and turns on approval for high impact roles.
.EXAMPLE
    ./Set-PimRoleSettings.ps1 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param([string]$ConfigPath = "$PSScriptRoot/../config/pim-role-settings.json")

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'RoleManagementPolicy.ReadWrite.Directory', 'Group.Read.All'

$config = Get-Content $ConfigPath -Raw | ConvertFrom-Json
$approvers = Get-IamGroup -DisplayName $config.approverGroup
if (-not $approvers) { throw "Approver group '$($config.approverGroup)' was not found." }
if (@(Get-IamGraphCollection -Path "/groups/$($approvers.id)/members?`$select=id").Count -eq 0) {
    throw 'The approver group is empty. Activation requests would never be approved.'
}

$target = @{
    '@odata.type'       = 'microsoft.graph.unifiedRoleManagementPolicyRuleTarget'
    caller              = 'EndUser'
    operations          = @('All')
    level               = 'Assignment'
    inheritableSettings = @()
    enforcedSettings    = @()
}

foreach ($role in $config.roles) {
    $filter = [uri]::EscapeDataString("scopeId eq '/' and scopeType eq 'DirectoryRole' and roleDefinitionId eq '$($role.templateId)'")
    $assignment = Get-IamGraphCollection -Path "/policies/roleManagementPolicyAssignments?`$filter=$filter" | Select-Object -First 1
    if (-not $assignment) { throw "No PIM policy was found for $($role.name)." }

    $enabled = @('MultiFactorAuthentication', 'Justification')
    if ($role.requireTicket) { $enabled += 'Ticketing' }

    $approvalSetting = @{
        isApprovalRequired               = $role.requireApproval
        isApprovalRequiredForExtension   = $false
        isRequestorJustificationRequired = $true
        approvalMode                     = 'SingleStage'
        approvalStages                   = @(@{
                approvalStageTimeOutInDays      = 1
                isApproverJustificationRequired = $true
                escalationTimeInMinutes         = 0
                isEscalationEnabled             = $false
                primaryApprovers                = @(@{ '@odata.type' = '#microsoft.graph.groupMembers'; groupId = $approvers.id })
                escalationApprovers             = @()
            })
    }

    $rules = @(
        @{
            '@odata.type'        = '#microsoft.graph.unifiedRoleManagementPolicyExpirationRule'
            id                   = 'Expiration_EndUser_Assignment'
            isExpirationRequired = $true
            maximumDuration      = $role.maxActivation
            target               = $target
        },
        @{
            '@odata.type' = '#microsoft.graph.unifiedRoleManagementPolicyEnablementRule'
            id            = 'Enablement_EndUser_Assignment'
            enabledRules  = $enabled
            target        = $target
        },
        @{
            '@odata.type' = '#microsoft.graph.unifiedRoleManagementPolicyApprovalRule'
            id            = 'Approval_EndUser_Assignment'
            setting       = $approvalSetting
            target        = $target
        }
    )
    foreach ($rule in $rules) {
        if ($PSCmdlet.ShouldProcess($role.name, "Update rule $($rule.id)")) {
            Invoke-IamGraph -Method PATCH -Path "/policies/roleManagementPolicies/$($assignment.policyId)/rules/$($rule.id)" -Body $rule | Out-Null
        }
    }
}
