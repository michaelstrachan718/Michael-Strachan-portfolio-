# Case study 1: Scaling MobileIron from about 100 to 36,000+ devices

[Back to case studies](../README.md)

| | |
|---|---|
| **Environment** | Academic health system, 300,000+ users, HIPAA regulated |
| **Starting point** | BlackBerry Enterprise Server, BlackBerry devices only |
| **Result** | 36,000+ devices enrolled in six months, about 90% adoption |
| **My role** | Ran the evaluation, built the cost models, designed and led the rollout |

## The problem

The hospital ran only BlackBerry devices on BlackBerry Enterprise Server. They were secure, but they could not run modern apps. There was no app store to draw from, and the hospital could not build its own apps for the platform. Clinicians needed mobile access to email, MFA and the EHR, and the platform could not deliver it.

## The decision

I ran a proof of concept that compared three platforms side by side: **MobileIron**, **VMware** and **Citrix XenMobile**. I also ran the RFP and built the cost models that leadership used to decide.

MobileIron won on four points:

| Factor | Why it mattered |
|---|---|
| Device coverage | One platform for iOS, Android, Windows and macOS, phones and laptops alike |
| Scale | Built to grow well past the first rollout |
| Fit | Worked with the Active Directory, email and certificate setup already in place |
| Price | Negotiated pricing that saved the hospital millions of dollars over the contract |

## How it worked

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
flowchart LR
    subgraph Supply [Supply chain]
        A[Apple] --> R[Reseller partner]
        C[Carriers] --> R
    end
    R -->|serials assigned| DEP[Apple Device Enrollment]
    DEP -->|zero touch| D[New device powered on]
    D --> MI[MobileIron]
    AD[(Active Directory)] --> MI
    CA[Certificate authority] -->|identity and email certificates| MI
    MI -->|configuration package| P[Email, Duo, Epic and clinical apps]
    P --> U([Clinician ready on day one])
```

**Zero touch enrollment.** Leadership was not yet sold on Apple's Device Enrollment Program. I made the case that devices this expensive, carrying patient data, need a safety net: a supervised device that the hospital can always lock and wipe. HIPAA made that a requirement, not a nice to have. Leadership approved it, and devices went from the box to the user without a technician touching them.

**Identity and email.** MobileIron connected to Active Directory and delivered email and identity through certificates and configuration profiles, so users never typed a password into a mail app.

**Supply chain.** I met with Apple, the carriers and our reseller partner to plan ordering and delivery. Thirty six thousand devices cannot arrive at once, so we ordered and rolled out in **waves of 10,000**.

**One configuration package.** Every enrolled device received email, Duo, Epic and every other hospital system that offered a mobile app, already connected. The device was useful the moment it was set up.

## The hardest part was people, not technology

The real risk was adoption. A working platform means nothing if staff do not enroll. I solved it in three ways:

* **Training everyone already had to take.** I partnered with marketing and continuing education to add the program to the annual training and updates that every employee completes, so the whole hospital knew what was coming and which apps would be available.
* **Access requirements.** Hospital apps on mobile required enrollment, which gave people a reason to enroll.
* **Support where people were.** Enrollment campaigns, walk up support, enrollment guides for staff and runbooks for technicians.

Each wave started with a pilot group, then satisfaction surveys and check ins with stakeholders before the next one.

## Results

* About 100 to **36,000+ devices** in six months
* **About 90% adoption**
* Millions saved through the RFP and negotiation
* MobileIron (now Ivanti) published white papers on the rollout
* Later managed an **$8M+ mobility cost center** for the platform, licenses and Apple Volume Purchase Program apps

## What I would tell another team

1. **Sell supervision on risk, not convenience.** Leadership approved zero touch once it was framed as data protection.
2. **Plan the supply chain before the software.** Waves are set by how fast devices can be shipped and handed out.
3. **Adoption is a communications project.** Put it inside training people already take.

## Files

* [Rollout wave plan template](wave-plan-template.csv)
* [Platform evaluation criteria](evaluation-criteria.csv)
