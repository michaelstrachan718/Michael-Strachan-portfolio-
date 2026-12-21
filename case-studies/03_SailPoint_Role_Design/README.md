# Case study 3: Tiered role design in SailPoint IdentityIQ

[Back to case studies](../README.md)

| | |
|---|---|
| **Platform** | SailPoint IdentityIQ |
| **Goal** | Give each person the access their job needs, and no more |
| **Method** | Manager interviews, a base profile, then tiers that add access |
| **My role** | Built the role profiles and their configuration |

## The problem

Without roles, access is copied from whoever sat in the seat before, or requested one group at a time. People end up with more than they need, and nobody can explain why they have it.

## Start with the work, not the directory

I met with the manager of every group I built roles for and learned how their team's work actually flowed. Only then did I decide what access each role needed. That meant roles matched real jobs, and managers trusted them because they helped design them.

## The tier model

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
flowchart TB
    B[Base profile: what everyone in the group needs] --> T1[Tier 1: base plus groups for added duties]
    T1 --> T2[Tier 2: more groups as responsibility grows]
    T2 --> F[Full access: reserved for leadership]
```

* **Base profile.** The access every person in the group needs to do the job on day one.
* **Middle tiers.** Each one adds only the groups needed for more responsibility. This is just enough access, added in steps.
* **Full access.** The profile with every entitlement for the team, normally reserved for leadership.

Because each tier builds on the one below, a promotion is one change: move the person up a tier.

## Example

The [sample role model](sample-role-tiers.csv) shows the pattern for a fictional hospital pharmacy team.

| Tier | Example access added |
|---|---|
| Base | Pharmacy shared drive, medication reference app, team mailbox |
| Tier 1 | Inventory system, order verification queue |
| Tier 2 | Controlled substance reports, purchasing approvals |
| Full access | Team administration, all reports |

## Why it works

* **Least privilege by default.** New hires start at base.
* **Easier reviews.** Reviewers check one tier per person instead of dozens of groups.
* **Cleaner moves.** Changing jobs changes the tier, and old access goes with it.

## Files

* [Sample role tiers](sample-role-tiers.csv)
* [Manager interview guide](manager-interview-guide.md)
