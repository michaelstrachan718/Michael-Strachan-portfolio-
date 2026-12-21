# SAML troubleshooting runbook

[Back to Project 2](README.md)

## First three questions

1. **One user or everyone?** One user points to assignment or attributes. Everyone points to the certificate, a URL, or a policy.
2. **Which side shows the error?** An AADSTS code comes from Entra ID. Any other message comes from the app, after Entra ID has already said yes.
3. **What changed?** Check the audit log for the app over the last 24 hours.

## Common errors

| Symptom | Likely cause | Fix |
|---|---|---|
| AADSTS50105 | User is not assigned to the app | Add the user to the app's group. Nested groups do not count. |
| AADSTS50011 | Reply URL in the request does not match | Copy the exact URL from the error into the app's reply URLs |
| AADSTS700016 | Entity ID was not found in this tenant | Match the identifier to the issuer the app sends |
| AADSTS75011 | App asked for one sign in method, user used another | Ask the vendor to stop sending RequestedAuthnContext |
| AADSTS53003 | Blocked by Conditional Access | Open the sign in log and read the Conditional Access tab |
| App says signature is invalid | App still trusts the old certificate | Upload the current certificate to the app |
| App says assertion expired or not yet valid | Clock on the app server is wrong | Fix time sync |
| App says user not found | Name ID does not match the username in the app | Compare the Name ID claim with the app's user record |
| Sign in works, wrong permissions | Group claim is missing or in the wrong format | Check whether the app expects group names or object IDs |

## Reading the assertion

Capture the sign in with the browser's developer tools, find the POST to the reply URL, and decode the `SAMLResponse` value from Base64. Check these in order:

| Field | Must match |
|---|---|
| Issuer | The Entra ID identifier configured in the app |
| Audience | The app's entity ID |
| Recipient | The reply URL |
| NotBefore and NotOnOrAfter | The current time |
| NameID | The username in the app |

> An assertion works like a temporary password. Decode it on your own machine, never on a public website, and never paste one into a ticket.
