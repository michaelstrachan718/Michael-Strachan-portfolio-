# Lab setup

[Back to portfolio](../README.md)

> Use a separate test tenant. Never run these scripts against a tenant that real people depend on.

## What you need

| Item | Notes |
|---|---|
| Microsoft Entra test tenant | Any tenant where you are Global Administrator |
| Entra ID P2 | Covers all three projects. A free trial is offered in the admin center for most new tenants. |
| PowerShell 7 | Runs on Windows, macOS and Linux |
| Graph module | `Install-Module Microsoft.Graph.Authentication -Scope CurrentUser` |
| Two FIDO2 keys | Recommended for the emergency accounts |
| Intune (optional) | Only for CA008 |
| Log Analytics workspace (optional) | Only for the KQL queries |

## Steps

1. **Create two emergency accounts by hand** in the admin center. Make them cloud only on the `.onmicrosoft.com` domain, assign Global Administrator permanently, and register a FIDO2 key on each.
2. **Create the lab users and groups.**

   ```powershell
   ./shared/New-LabEnvironment.ps1 -TenantDomain yourtenant.onmicrosoft.com -WhatIf
   ./shared/New-LabEnvironment.ps1 -TenantDomain yourtenant.onmicrosoft.com
   ```

3. **Add both emergency accounts to `SG-IAM-BreakGlass`.**
4. **Turn off security defaults**, which cannot run alongside enabled Conditional Access policies. Do this just before you turn on the first policy, so the tenant is not left without MFA.
5. **Work through the projects in order.** Project 1 protects the accounts that projects 2 and 3 rely on.

Lab users get random passwords that are never displayed. To sign in as one, reset the password or issue a Temporary Access Pass.

## Naming standard

| Prefix | Meaning | Example |
|---|---|---|
| `SG-IAM-` | Identity platform groups | `SG-IAM-BreakGlass` |
| `SG-CA-` | Conditional Access targeting | `SG-CA-Pilot` |
| `SG-APP-` | Access to one application | `SG-APP-SamlToolkit-Users` |
| `SG-ROLE-` | Eligible for one admin role | `SG-ROLE-Helpdesk-Eligible` |
| `CA000:` | Conditional Access policy number | `CA002: All users require MFA` |

## Clean up

Delete the Conditional Access policies first, then the access review, enterprise app, users and groups. If you turned security defaults off, turn them back on.
