![Identity and Access Management Portfolio by Michael D. Strachan](assets/banner.svg)

[![Validate](../../actions/workflows/validate.yml/badge.svg)](../../actions/workflows/validate.yml)
![Platform](https://img.shields.io/badge/platform-Microsoft%20Entra%20ID-1F3864)
![Automation](https://img.shields.io/badge/automation-PowerShell%207%20%2B%20Graph-2E75B6)
![License](https://img.shields.io/badge/license-MIT-5B6B82)

# Identity and Access Management Portfolio

Three connected Microsoft Entra ID projects that answer the questions every access program has to answer:

1. **Is it really you, and is this sign in safe?** Zero Trust and Conditional Access
2. **How do you reach your apps, and how fast do you lose them when you leave?** Enterprise SSO and provisioning
3. **Who holds power, for how long, and who checks?** RBAC, PIM and governance

Everything is built around one fictional company, **Contoso Health**, a regional healthcare provider with clinical, finance, HR and IT staff. The policies are stored as code, the scripts default to safe settings, and every design choice comes with the reason behind it.

<p align="center">
  <a href="01_Project_Zero_Trust/README.md"><img src="assets/card-zero-trust.svg" width="32%" alt="Project 1: Zero Trust and Conditional Access"></a>
  <a href="02_Project_Enterprise_SSO/README.md"><img src="assets/card-sso.svg" width="32%" alt="Project 2: Enterprise SSO and Provisioning"></a>
  <a href="03_Project_RBAC_Governance/README.md"><img src="assets/card-governance.svg" width="32%" alt="Project 3: RBAC, PIM and Governance"></a>
</p>

## Try it in one minute

This detector finds people who hold access that should never be combined. It runs on fictional data with no tenant and no sign in.

![Terminal output showing three separation of duties conflicts](assets/terminal-sod.svg)

```powershell
# From the root of this repo, in PowerShell 7
./03_Project_RBAC_Governance/scripts/Find-SodConflicts.ps1 | Format-Table Severity, RuleId, User, Conflict
```

## Case studies from real work

Projects I delivered in a large New York City health system, written up with the decisions behind them. [Overview of all case studies](docs/CASE_STUDIES.md).

| Case study | Result |
|---|---|
| [Scaling MobileIron](04_Case_Study_MobileIron_Scale/README.md) | About 100 to 36,000+ devices in six months, about 90% adoption |
| [Moving macOS to Jamf](05_Case_Study_Jamf_Migration/README.md) | About 15,000 devices moved with no wipes; quarterly release train |
| [SailPoint role design](06_Case_Study_SailPoint_Roles/README.md) | Tiered roles built from manager interviews |
| [CyberArk privileged access](08_Case_Study_CyberArk_PAM/README.md) | Safes with three accounts per system; support runbook |
| [PrinterLogic hospital printing](09_Case_Study_PrinterLogic_Print/README.md) | 15,000 printers, badge release printing, Epic print paths |
| [Duo MFA operations](07_Case_Study_Duo_MFA/README.md) | Second engineer for the platform; wrote the support knowledge base |

## How the projects fit together

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','tertiaryTextColor':'#14264A','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
flowchart LR
    U([User or admin]) --> CA{Conditional Access}
    CA -->|legacy protocol or device code| X[Blocked]
    CA -->|risky sign in| M[Fresh MFA]
    CA -->|normal sign in| T[Token issued]
    M --> T
    T --> SSO[SAML and OIDC apps]
    T --> PIM[PIM activation]
    PIM -->|time limited| R[Admin role]
    HR[(HR record)] -->|joiner, mover, leaver| G[Security groups]
    G --> SSO
    G --> PIM
    AR[Access reviews] -->|remove what is not needed| G

    subgraph P1 [Project 1: Zero Trust]
        CA
        M
        X
    end
    subgraph P2 [Project 2: SSO and provisioning]
        SSO
    end
    subgraph P3 [Project 3: RBAC and governance]
        PIM
        R
        AR
    end
```

## Projects

### 1. [Zero Trust and Conditional Access](01_Project_Zero_Trust/README.md)

Eight Conditional Access policies as JSON, deployed by a script that starts in report only mode and refuses to run unless two emergency accounts are in place.

**Shows:** MFA, authentication methods, security groups, Conditional Access, risk based access, Zero Trust principles

### 2. [Enterprise SSO and Application Provisioning](02_Project_Enterprise_SSO/README.md)

One script takes a SAML app from nothing to working SSO with group based access. A second script finds signing certificates before they expire. Includes a SCIM mapping and a troubleshooting runbook.

**Shows:** enterprise applications, SAML federation, SSO, group based access, provisioning

### 3. [RBAC, PIM and Identity Governance](03_Project_RBAC_Governance/README.md)

A role matrix, just in time admin access with approval, quarterly access reviews, and a detector for toxic combinations of access.

**Shows:** least privilege, administrative roles, PIM, access reviews, separation of duties, joiner mover leaver process

## Skills map

| Skill | Where to see it |
|---|---|
| Conditional Access and MFA | [Policies as code](01_Project_Zero_Trust/policies), [rollout plan](01_Project_Zero_Trust/README.md#rollout-plan) |
| SAML federation and claims | [Claims design](02_Project_Enterprise_SSO/config/saml-claims.csv), [troubleshooting runbook](02_Project_Enterprise_SSO/TROUBLESHOOTING.md) |
| Provisioning | [SCIM attribute mapping](02_Project_Enterprise_SSO/config/scim-attribute-mapping.csv) |
| RBAC and least privilege | [Role matrix](03_Project_RBAC_Governance/config/role-matrix.csv) |
| PIM | [Role settings](03_Project_RBAC_Governance/config/pim-role-settings.json) |
| Governance and audit | [Control mapping](docs/CONTROL_MAPPING.md) for NIST, ISO 27001 and HIPAA |
| Automation | PowerShell 7 with Microsoft Graph, `-WhatIf` on every script that makes a change |
| Detection | KQL for [sign ins](01_Project_Zero_Trust/queries) and [privileged activity](03_Project_RBAC_Governance/queries) |

## Project status

| Project | Design | Code | Live tenant evidence |
|---|---|---|---|
| 1. Zero Trust | Complete | Complete, tested offline | Planned |
| 2. Enterprise SSO | Complete | Complete, tested offline | Planned |
| 3. RBAC and governance | Complete | Complete, tested offline | Planned |

Tested offline means each script was run against simulated Microsoft Graph responses. Screenshots and results from the lab tenant are added to each project's `evidence` folder as the labs are run.

## Repository structure

```text
Michael-Strachan-portfolio-
├── 01_Project_Zero_Trust          Conditional Access policies, scripts, KQL
├── 02_Project_Enterprise_SSO      SAML onboarding, SCIM mapping, runbook
├── 03_Project_RBAC_Governance     PIM, access reviews, separation of duties
├── 04_Case_Study_MobileIron_Scale  Real project: 100 to 36,000+ devices
├── 05_Case_Study_Jamf_Migration    Real project: macOS move, releases, patching
├── 06_Case_Study_SailPoint_Roles   Real project: tiered role design
├── 07_Case_Study_Duo_MFA           Real project: MFA operations
├── 08_Case_Study_CyberArk_PAM      Real project: privileged access
├── 09_Case_Study_PrinterLogic_Print Real project: hospital printing
├── data                           Fictional users and groups
├── docs                           Lab setup and control mapping
├── shared                         Graph helper module and lab builder
├── tests                          Checks that run on every push
└── .github/workflows              Validation pipeline
```

To build it yourself, follow the [lab setup guide](docs/LAB_SETUP.md).

## About me

I'm Michael D. Strachan, a Brooklyn based IT professional with nearly 20 years of enterprise experience, most of it in healthcare. My work covers identity and access management, endpoint security and IT program management. I scaled a mobile device platform from about 100 devices to more than 36,000 in a HIPAA regulated environment, and was part of the team that moved a workforce from Duo to Entra ID and Microsoft Authenticator.

**Certifications:** CISM, PMP, CompTIA Security+, ITIL Foundation

**Connect:** [LinkedIn](https://www.linkedin.com/in/michael-strachan-cism-pmp-cspo-84a75532)

---

*Contoso Health and every user in this repo are fictional. This is a lab for learning and demonstration, and contains no employer data, configuration or credentials.*
