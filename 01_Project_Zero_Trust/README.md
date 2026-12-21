# Project 1: Zero Trust and Conditional Access

[Back to portfolio](../README.md)

## The problem

Contoso Health relies on passwords plus scattered per user MFA. Old mail protocols are still open, admins use the same sign in rules as everyone else, and nobody can say what would break if the rules were tightened.

**Goal:** check every sign in, require the strongest proof from the most powerful accounts, and get there without locking anyone out.

## Decision flow

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','tertiaryTextColor':'#14264A','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
flowchart TD
    A[Sign in attempt] --> B{Legacy protocol or device code?}
    B -->|Yes| X[Block]
    B -->|No| C{Admin role?}
    C -->|Yes| D[Phishing resistant MFA]
    C -->|No| E[MFA]
    D --> F{Risk detected?}
    E --> F
    F -->|Risky sign in| G[Fresh MFA]
    F -->|High risk user| H[MFA and password change]
    F -->|None| I{Sensitive app?}
    G --> I
    H --> I
    I -->|Yes| J[Compliant device required]
    I -->|No| K[Access granted]
    J --> K
```

This is a simplified view. Entra ID evaluates all matching policies together, and every one of them must be satisfied. A block always wins.

## The policies

| Policy | Who | Control | Why |
|---|---|---|---|
| [CA001](policies/CA001_Admins_require_phishing_resistant_MFA.json) | 15 admin roles | Phishing resistant MFA | Push approvals and codes can be phished. Admin accounts are the first target. |
| [CA002](policies/CA002_All_users_require_MFA.json) | Everyone | MFA | Removes the password as a single point of failure |
| [CA003](policies/CA003_Block_legacy_authentication.json) | Everyone | Block | Legacy protocols cannot do MFA, so they bypass CA002 |
| [CA004](policies/CA004_Block_device_code_flow.json) | Everyone | Block | Attackers trick users into approving a code for a device they do not own |
| [CA005](policies/CA005_Protect_security_info_registration.json) | Members | MFA outside trusted locations | Stops a stolen password from being used to register the attacker's own MFA method |
| [CA006](policies/CA006_Risky_sign_in_requires_MFA.json) | Everyone | Fresh MFA | Reacts to medium and high sign in risk |
| [CA007](policies/CA007_High_risk_user_requires_password_change.json) | Members | MFA and password change | Clears leaked credentials without a help desk call |
| [CA008](policies/CA008_Sensitive_app_requires_compliant_device.json) | Everyone, one app | MFA and compliant device | Keeps sensitive data off unmanaged devices |

CA001 to CA005 and CA008 need Entra ID P1. CA006 and CA007 need P2. CA008 also needs Intune to report device compliance.

## Design decisions

* **Emergency access comes first.** Two cloud only accounts sit in `SG-IAM-BreakGlass`, which is excluded from every policy. The deployment script stops if the group has fewer than two members. The group is role assignable, so a Groups Administrator cannot quietly add someone to it.
* **Excluded does not mean weak.** Microsoft now requires MFA for admin portals no matter what Conditional Access says, so both emergency accounts use FIDO2 keys, and [any sign in raises an alert](queries/break_glass_sign_in.kql).
* **Report only is the starting point.** The script never turns a policy on. A person does that after reading the impact data.
* **Risk policies are separate.** Sign in risk and user risk call for different fixes. Putting both in one policy would mean it only applies when both are present.
* **One known gap is accepted.** Users who are fully passwordless cannot complete a password change, so CA007 needs a help desk path for them.

## Rollout plan

| Ring | Who | Exit test |
|---|---|---|
| 0 | Report only, everyone | 14 days of data, every failure explained |
| 1 | IAM team | Both emergency accounts tested, no blocked admins |
| 2 | `SG-CA-Pilot` | Help desk volume stays normal for one week |
| 3 | Everyone | Weekly check of blocked sign ins for one month |

**Rollback:** set the one policy back to report only. If admins are locked out, sign in with an emergency account and do the same.

## Run it

```powershell
cd 01_Project_Zero_Trust/scripts

# 1. Who is not ready?
./Get-MfaReadiness.ps1 -OutputPath ./mfa-readiness.csv

# 2. Ring 0: preview, then deploy to everyone in report only mode
./Deploy-ConditionalAccess.ps1 -WhatIf
./Deploy-ConditionalAccess.ps1

# 3. Rings 1 and 2: narrow to the pilot group, then turn policies on in the admin center
./Deploy-ConditionalAccess.ps1 -UsePilotGroup

# 4. Ring 3: widen to everyone
./Deploy-ConditionalAccess.ps1
```

For ring 1, put only the IAM team in `SG-CA-Pilot`. CA001 targets admin roles, so the pilot switch does not narrow it. Turn it on last, after every admin has a phishing resistant method.

During ring 0, use [report_only_impact.kql](queries/report_only_impact.kql) and [legacy_authentication.kql](queries/legacy_authentication.kql) to see who would be affected. Both need sign in logs sent to a Log Analytics workspace.

> **Step 4 has immediate effect.** Policies that are already on apply to everyone as soon as it runs, so finish ring 2 first.

## Test plan

| # | Test | Expected result |
|---|---|---|
| 1 | Admin signs in with Authenticator push only | Denied, asked for a phishing resistant method |
| 2 | Admin signs in with a FIDO2 key | Allowed |
| 3 | Standard user signs in from a new browser | MFA prompt |
| 4 | Sign in through device code flow | Blocked |
| 5 | Register a new method from an untrusted network | MFA required first |
| 6 | Emergency account signs in to the admin center | Allowed with FIDO2, alert raised |
| 7 | Pilot user opens the sensitive app on an unmanaged device | Blocked |

Results are recorded in the [evidence folder](evidence/README.md).
