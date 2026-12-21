<#
.SYNOPSIS
    Creates a recurring quarterly access review for a group, decided by one named reviewer.
.DESCRIPTION
    No response counts as a denial. Role assignable groups are never auto applied by this
    script, so a person checks the result before privileged access is removed.
.EXAMPLE
    ./New-AccessReview.ps1 -GroupName 'SG-APP-SamlToolkit-Users' -ReviewerUpn 'frank.hill@contosohealthlab.onmicrosoft.com'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$GroupName,
    [Parameter(Mandatory)][string]$ReviewerUpn,
    [ValidateRange(3, 28)][int]$DurationDays = 14
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'AccessReview.ReadWrite.All', 'Group.Read.All', 'User.Read.All'

$group = Get-IamGroup -DisplayName $GroupName
if (-not $group) { throw "Group '$GroupName' was not found." }
$reviewer = Invoke-IamGraph -Path "/users/$([uri]::EscapeDataString($ReviewerUpn))"
$autoApply = -not [bool]$group.isAssignableToRole
$start = (Get-Date).AddDays(1)

if ($PSCmdlet.ShouldProcess($GroupName, "Create quarterly access review, auto apply = $autoApply")) {
    Invoke-IamGraph -Method POST -Path '/identityGovernance/accessReviews/definitions' -Body @{
        displayName             = "Quarterly review: $GroupName"
        descriptionForAdmins    = 'Created from the IAM portfolio lab.'
        descriptionForReviewers = 'Approve only people who still need this access for their current job.'
        scope                   = @{
            '@odata.type' = '#microsoft.graph.accessReviewQueryScope'
            query         = "/groups/$($group.id)/transitiveMembers"
            queryType     = 'MicrosoftGraph'
        }
        reviewers               = @(@{ query = "/users/$($reviewer.id)"; queryType = 'MicrosoftGraph' })
        settings                = @{
            mailNotificationsEnabled        = $true
            reminderNotificationsEnabled    = $true
            justificationRequiredOnApproval = $true
            recommendationsEnabled          = $true
            defaultDecisionEnabled          = $true
            defaultDecision                 = 'Deny'
            autoApplyDecisionsEnabled       = $autoApply
            instanceDurationInDays          = $DurationDays
            recurrence                      = @{
                pattern = @{ type = 'absoluteMonthly'; interval = 3; dayOfMonth = [math]::Min($start.Day, 28) }
                range   = @{ type = 'noEnd'; startDate = $start.ToString('yyyy-MM-dd') }
            }
        }
    }
}
