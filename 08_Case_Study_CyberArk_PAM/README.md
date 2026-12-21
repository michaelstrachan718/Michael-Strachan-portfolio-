# Case study 8: Privileged access with CyberArk

[Back to portfolio](../README.md)

| | |
|---|---|
| **Platform** | CyberArk privileged access management |
| **Experience** | About five years of hands on support and configuration |
| **Environment** | Academic health system, 300,000+ users, HIPAA regulated |
| **My role** | Built safes, set up privileged accounts, supported the people who used them |

## The problem

Every critical system has accounts that can do anything: install software, change settings, read every record. If those passwords live in spreadsheets or in someone's head, one leaked password puts the whole system at risk. CyberArk stores them in a vault, controls who can use them, and keeps a record of every use.

## Safes: where privileged passwords live

A safe is a locked container in the vault. I built safes so that each one held the accounts for a system, and only the people who managed that system could reach them.

## Three accounts per system

We followed a simple policy: every system gets three privileged accounts.

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0'}}}%%
flowchart LR
    S[(Safe for one system)] --> P[Primary admin account]
    S --> B[Backup admin account]
    S --> G[Break glass account]
    P -->|daily admin work| W([Administrators])
    B -->|when the primary is locked or failing| W
    G -->|emergency only, every use reviewed| E([Approved emergency use])
```

| Account | Purpose |
|---|---|
| Primary admin | Day to day administration |
| Backup admin | Keeps work going if the primary is locked out or broken |
| Break glass | Last resort for an emergency, used rarely and reviewed every time |

**Why it works.** No system depends on a single account, and emergency access is planned ahead of time, not improvised in the middle of an outage.

## Supporting the people who use it

Most of my CyberArk work was helping administrators get the access they needed, quickly and safely. The common issues:

| Issue | What it usually meant | Fix |
|---|---|---|
| Password does not work | The password was changed on the system outside CyberArk, so the vault and the system disagree | **Reconcile the account**, so CyberArk resets it and both match again |
| Cannot check out a password | The user is not a member of the safe, or the account is already checked out | Confirm the safe membership and the account status |
| Session fails to open | Connection or account problem between CyberArk and the target system | Test the connection, check the account, reconcile if needed |

Full steps are in the [support runbook](support-runbook.md).

## What I would tell another team

1. **Design for failure.** The backup and break glass accounts exist for the day something goes wrong.
2. **Keep the vault the source of truth.** Changing a password outside CyberArk is what breaks it. Reconciliation puts it back, but training people not to do it matters more.
3. **Fast support builds trust.** If the vault slows people down, they look for ways around it.

## Files

* [Support runbook](support-runbook.md)
* [Safe design template](safe-design-template.csv)
