# Project 3: RBAC, PIM and Identity Governance

[Back to portfolio](../README.md)

## The problem

Admin rights at Contoso Health were handed out over the years and never taken back. Service desk staff hold broad roles around the clock, nobody approves high impact changes, and auditors keep asking for proof that access is reviewed.

**Goal:** no standing admin access beyond emergency accounts, a second person involved in high impact work, and a review that removes what people no longer need.

## Life of a privileged request

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','tertiaryTextColor':'#14264A','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
stateDiagram-v2
    [*] --> Eligible: Added to role group
    Eligible --> Requested: MFA, reason and ticket
    Requested --> Active: Low impact role
    Requested --> Waiting: High impact role
    Waiting --> Active: Approved
    Waiting --> Eligible: Denied or timed out
    Active --> Eligible: Time limit reached
    Eligible --> [*]: Review denied or 180 days passed
```

## Role design

| Job function | Entra role | Access | Limit | Approval |
|---|---|---|---|---|
| Service desk | Helpdesk Administrator | Eligible | 8 hours | No |
| Identity operations | User Administrator | Eligible | 4 hours | No |
| Application team | Application Administrator | Eligible | 2 hours | Yes |
| Security operations | Security Reader | Active | Always on | No |
| Audit | Global Reader | Eligible | 8 hours | No |
| Emergency access | Global Administrator | Active | Always on | No |

Reasons for each row are in the [role matrix](config/role-matrix.csv). The three eligible admin roles are configured from [pim-role-settings.json](config/pim-role-settings.json). The other rows are assigned by hand.

## Design decisions

* **Application Administrator is treated as high impact.** It can add credentials to an existing app and then act with that app's permissions, which may be greater than the admin's own. That makes it a quiet path to more access, so it needs approval and has the shortest window.
* **Time limits follow the job.** Eight hours covers a service desk shift. A limit that is too short trains people to ask for something permanent.
* **Eligibility expires after 180 days.** If a review is missed, access still ends.
* **No answer means no access.** Reviews default to deny when the reviewer does not respond.
* **Privileged reviews are applied by a person.** App access is removed automatically. For admin groups someone checks the result first, because one careless review could take out the whole on call team.
* **Emergency accounts stay outside PIM.** They have to work on the day PIM does not.

## Separation of duties detector

[Find-SodConflicts.ps1](scripts/Find-SodConflicts.ps1) compares who holds what against [a rule list](config/sod-rules.csv) and reports toxic combinations. It works offline, so you can run it right now.

```powershell
./03_Project_RBAC_Governance/scripts/Find-SodConflicts.ps1 | Format-Table
```

Output from the [sample data](config/sample-entitlements.csv), all fictional:

| Severity | Rule | User | Conflict | Risk |
|---|---|---|---|---|
| High | SOD-01 | ben.okafor | AP-CreateVendor + AP-ApprovePayment | One person could create a fake vendor and pay it |
| High | SOD-03 | elena.rossi | IAM-GrantAccess + IAM-CertifyAccess | One person could grant access and then approve it in the review |
| Medium | SOD-04 | dev.patel | DEV-CommitCode + OPS-DeployProduction | Changes could reach production with no second person |

Not every conflict can be removed. On a small team the answer may be a compensating control, such as a manager checking a monthly log, with a named owner and an end date.

## Joiner, mover, leaver

| Event | Trigger | What happens | Target |
|---|---|---|---|
| Joiner | HR record created | Account created, department group added, Temporary Access Pass issued | Ready on day one |
| Mover | Department or title changes | New group added, **old group removed**, manager notified | Within 1 business day |
| Leaver, planned | End date reached | Account disabled, sessions revoked, groups removed | Same day |
| Leaver, urgent | Call from HR or Security | Disable, revoke sessions, reset password, wipe company data from devices | Within 15 minutes |

Movers are where access quietly builds up. Most processes add the new access and forget to remove the old, which is how separation of duties conflicts are born.

## Run it

```powershell
cd 03_Project_RBAC_Governance/scripts

# 1. See where standing access exists today
./Get-PrivilegedAccessReport.ps1 -OutputPath ./before.csv

# 2. Set activation rules before anyone becomes eligible
./Set-PimRoleSettings.ps1 -WhatIf
./Set-PimRoleSettings.ps1

# 3. Make the role groups eligible
./New-PimEligibleAssignment.ps1 -Justification 'Lab rollout'

# 4. Start a quarterly review
./New-AccessReview.ps1 -GroupName 'SG-APP-SamlToolkit-Users' -ReviewerUpn 'frank.hill@yourtenant.onmicrosoft.com'
```

PIM and these access reviews need Entra ID P2.

## Test plan

| # | Test | Expected result |
|---|---|---|
| 1 | Carla activates Helpdesk Administrator with a ticket number | Active for up to 8 hours |
| 2 | Carla tries again with no ticket number | Request refused |
| 3 | Dev activates Application Administrator | Waits for approval |
| 4 | Frank approves | Active for up to 2 hours |
| 5 | The time limit passes | Role is gone with no action from anyone |
| 6 | Reviewer ignores the access review | Members are removed when it closes |
| 7 | Privileged access report runs again | No findings left |

Results are recorded in the [evidence folder](evidence/README.md).
