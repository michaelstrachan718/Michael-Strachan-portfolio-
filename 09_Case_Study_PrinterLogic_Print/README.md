# Case study 9: Hospital printing with PrinterLogic

[Back to portfolio](../README.md)

| | |
|---|---|
| **Platform** | Vasion PrinterLogic, integrated with Imprivata badge sign in and Epic |
| **Fleet** | About 15,000 printers, multifunction and standard |
| **Environment** | Academic health system, HIPAA regulated |
| **My role** | Senior technical specialist assigned to the printing group, who grew into its principal solutions architect; main vendor contact for three years; Imprivata integration lead |

## How I got here

I joined the printing group as a senior technical specialist. I learned the platform from a less senior colleague who already knew it well, then built on that foundation to design a whole new way of working for hospital printing. That is how I became the group's principal solutions architect.

## The problem

Fifteen thousand printers of many makes and models means thousands of drivers, constant break and fix calls, and patient information sitting in output trays where anyone can pick it up.

## Two print paths, each built for its job

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#DCE6FA','primaryTextColor':'#14264A','primaryBorderColor':'#2E4C8A','lineColor':'#5C78B0','secondaryColor':'#FBE7BF','tertiaryColor':'#F3F6FC','edgeLabelBackground':'#FFFFFF','clusterBkg':'#F3F6FC','clusterBorder':'#5C78B0'}}}%%
flowchart LR
    W[Clinician workstation] -->|general documents| Q[Secure release queue]
    Q --> B{Badge tap at any multifunction printer}
    B -->|Imprivata confirms who it is| M[Job prints]
    E[Epic clinical print] -->|labels, orders, patient documents| N[Nearest nurse station or physician printer]
```

**Follow me printing for general work.** Staff print from any workstation to a secure queue on the multifunction printers. The job only comes out when they walk up and tap their ID badge, which Imprivata uses to confirm who they are. Nothing waits in a tray for the wrong person to take, and staff can pick up their job at any printer.

**Direct printing for Epic.** Clinical output from Epic goes straight to the printer closest to the care team, at the nurse station or the physician's work area. Clinical documents are needed right away and in the right spot, so they skip the release step.

## Keeping 15,000 printers manageable

| What I built | Why it mattered |
|---|---|
| A driver library for every printer model, using standard PCL6 drivers | One trusted source, so the wrong driver never reached a workstation |
| A separate driver library for multifunction printers | Their extra features, like scanning and secure release, need their own drivers |
| A knowledge base of common issues | The service desk could fix routine problems without escalating |
| Support documentation for every fix | Anyone could follow the same steps and get the same result |
| Personal introductions to leadership at the main campuses | I met each leader in person on my own initiative, so they understood the changes and knew they could call us directly for a quick fix |
| A white glove channel for leadership and VIPs | A dedicated shared mailbox, read by the printer admins and our leadership, so urgent requests from executives were handled even faster |

## Working with the vendor

For three years I was the hospital's main contact with Vasion PrinterLogic. I tested their recommended practices before applying them, held them accountable when the system had problems, and brought in our own subject matter experts so changes worked with the EHR and the wider network.

I was also the subject matter expert for connecting Imprivata badge sign in to PrinterLogic, and I pushed the PrinterLogic mobile print app to every managed mobile device, set up so users had almost nothing to configure.

## What I would tell another team

1. **Split print paths by urgency.** Secure release protects privacy, but clinical output has to print right where care happens.
2. **Own the driver library.** Most print problems start with the wrong driver.
3. **Write down every fix.** With 15,000 devices, the same problem will come back.

## Files

* [Print path design](print-path-design.csv)
* [Common issues knowledge base](print-kb-common-issues.md)
