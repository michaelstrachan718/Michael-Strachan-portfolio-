# Case study 2: Moving the macOS fleet to Jamf

[Back to case studies](../README.md)

| | |
|---|---|
| **Fleet** | About 15,000 Apple devices without cellular service |
| **Move** | From MobileIron to Jamf, with no device wipes |
| **Ongoing work** | App packaging, versioning and patching on a release schedule |
| **My role** | macOS subject matter expert; stood up Jamf and led the migration |

## One rule decided where every device lives

Leadership and I agreed on a simple rule that anyone could follow:

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
flowchart LR
    D[Apple device] --> Q{Has a cellular modem?}
    Q -->|Yes: iPhone, cellular iPad| MI[Stays on MobileIron]
    Q -->|No: Mac, WiFi iPad| J[Moves to Jamf]
```

Devices that need carrier management stay with the mobility platform. Devices that behave like computers go to the tool built for them.

## Migrating without wiping anyone

Re-enrolling 15,000 devices by hand was not an option. Instead:

1. **Serials first.** Because every device was already registered with Apple, I assigned each serial number to Jamf on the back end before anything changed on the device.
2. **One package.** A configuration package pushed to each device removed it from MobileIron and enrolled it in Jamf.
3. **No data lost.** Users kept their files and settings. Most barely noticed.

## Apps: a quarterly release train

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
flowchart LR
    O[App owner request] --> C{Checklist complete and tested?}
    C -->|Yes| R[Ships in this quarter's release]
    C -->|No| W[Waits for next quarter]
    R --> G[(Versioned in Git)]
```

* **AutoPkg** built packages from vendor sources, so packaging was repeatable.
* **A GitHub repository** held every package definition, so each change had a version and a history.
* **Every three months** was a release. App owners partnered with me on what they needed, but nothing shipped without a completed and tested [checklist](release-checklist.md). Missing it meant waiting for the next release. That gate kept untested changes off clinical machines.

## Patching without breaking clinical apps

**Security patches went out every month.** I called it Patch Tuesday:

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0','actorBkg':'#DCE6FA','signalColor':'#5C78B0','signalTextColor':'#5C78B0'}}}%%
flowchart LR
    P[Patches released] --> S[Sandbox test with clinical apps]
    S --> U[Super users and app SMEs: one month]
    U --> F{Feedback clean?}
    F -->|Yes| W[Rollout in waves]
    F -->|No| X[Fix or hold]
```

**Major macOS upgrades waited.** The fleet stayed on its current version until the new one had matured through several point releases. For example, while macOS 12 was new, the fleet stayed on 11.x and only moved once 12 reached 12.2.1. Security updates for the current version kept flowing the whole time. Full details are in the [version policy](macos-version-policy.md).

## Results

* About 15,000 devices moved with no wipes
* Every app change versioned and traceable
* A predictable release and patch rhythm that app owners could plan around

## Files

* [Release checklist template](release-checklist.md)
* [macOS version policy](macos-version-policy.md)
* [Example AutoPkg override](examples/GoogleChrome.jamf.recipe.yaml)
