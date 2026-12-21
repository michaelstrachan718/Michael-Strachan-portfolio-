# Project 2: Enterprise SSO and Application Provisioning

[Back to portfolio](../README.md)

## The problem

Each department at Contoso Health bought its own apps, each with its own password. New hires wait days for access. When someone leaves, nobody is sure which accounts are still open.

**Goal:** one identity for every app, access that comes from group membership, and accounts that close themselves when someone leaves.

## How a SAML sign in works

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','tertiaryTextColor':'#14264A','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
sequenceDiagram
    actor U as User
    participant SP as Application
    participant IDP as Entra ID
    U->>SP: Open the app
    SP->>U: Redirect with SAML request
    U->>IDP: SAML request
    IDP->>IDP: Authenticate and check Conditional Access
    IDP->>IDP: Is the user assigned to this app?
    IDP->>U: Signed SAML assertion
    U->>SP: Post assertion to the reply URL
    SP->>SP: Check signature, audience and time window
    SP->>U: Session started
```

## What gets built

| Piece | File |
|---|---|
| App onboarding script | [New-SamlEnterpriseApp.ps1](scripts/New-SamlEnterpriseApp.ps1) |
| Certificate expiry report | [Get-SamlCertificateExpiry.ps1](scripts/Get-SamlCertificateExpiry.ps1) |
| Claims sent to the app | [saml-claims.csv](config/saml-claims.csv) |
| Provisioning attribute map | [scim-attribute-mapping.csv](config/scim-attribute-mapping.csv) |
| Error runbook | [TROUBLESHOOTING.md](TROUBLESHOOTING.md) |

## SSO and provisioning do different jobs

| | SSO (SAML) | Provisioning (SCIM) |
|---|---|---|
| Question it answers | Can this person sign in right now? | Should this account exist at all? |
| When a user is disabled | New sign ins stop | The account inside the app is disabled too |
| Risk if missing | Another password to steal | Orphaned accounts, data and licenses left behind |

SSO alone does not finish the job. A disabled user cannot start a new SSO session, but the account inside the app can survive along with its API keys or a local password.

## Design decisions

* **Assignment is required.** With this off, every user in the tenant can sign in to the app. The onboarding script always turns it on.
* **Groups, never individuals.** Access is granted to `SG-APP-SamlToolkit-Users`. Joining or leaving the group is the only access change anyone makes, which gives access reviews one thing to check.
* **Only send the groups the app needs.** The claim is limited to groups assigned to the app. Sending every group leaks information and can exceed the 150 group limit for SAML tokens.
* **Certificates have an owner.** Each app gets a notification address and shows up in the expiry report. An expired certificate is an outage for every user of that app.
* **Pick a Name ID that will not change.** The user principal name is easy to read, but it changes when someone changes their name. Apps that hold long term records should key on an immutable value such as the employee ID.

## Run it

This uses the Microsoft Entra SAML Toolkit, a public test app.

```powershell
cd 02_Project_Enterprise_SSO/scripts

$app = @{
    DisplayName       = 'SAML Toolkit Lab'
    EntityId          = 'https://samltoolkit.azurewebsites.net'
    ReplyUrl          = 'https://samltoolkit.azurewebsites.net/SAML/Consume'
    SignOnUrl         = 'https://samltoolkit.azurewebsites.net/'
    GroupName         = 'SG-APP-SamlToolkit-Users'
    NotificationEmail = 'you@yourtenant.onmicrosoft.com'
}
./New-SamlEnterpriseApp.ps1 @app -WhatIf
./New-SamlEnterpriseApp.ps1 @app

./Get-SamlCertificateExpiry.ps1 -WarningDays 60
```

Next, register on the toolkit site, enter the values the script printed, and upload the signing certificate from the Entra admin center. The toolkit then gives you your own sign on and reply URLs that end in a number. Update the app with those before testing.

Add the claims from `saml-claims.csv` in the admin center under **Single sign on > Attributes & Claims**. The script does not set them.

The toolkit does not support SCIM, so the attribute map is a design for an app that does.

## Certificate rotation

1. Create the new certificate in Entra ID and leave it inactive
2. Send it to the app owner and confirm the app trusts it
3. Agree on a change window, because many apps accept only one certificate at a time
4. Activate the new certificate and test with one user
5. Remove the old certificate after a week with no errors

## Test plan

| # | Test | Expected result |
|---|---|---|
| 1 | Assigned user opens the app | Signed in with no extra password |
| 2 | Unassigned user opens the app | Error AADSTS50105 |
| 3 | User is removed from the group | Next sign in is denied |
| 4 | Reply URL is changed to a wrong value | Error AADSTS50011 |
| 5 | Certificate report runs | App listed with days left |

Results are recorded in the [evidence folder](evidence/README.md).
