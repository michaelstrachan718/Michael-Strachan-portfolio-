# Control mapping

[Back to portfolio](../README.md)

How each part of the portfolio supports common frameworks. This is a learning aid and not a compliance assessment.

| What was built | NIST SP 800-53 Rev. 5 | ISO/IEC 27001:2022 Annex A | HIPAA Security Rule |
|---|---|---|---|
| MFA and phishing resistant sign in | IA-2, IA-5 | A.5.17, A.8.5 | 164.312(d) |
| Conditional Access decisions | AC-3 | A.5.15, A.8.3 | 164.312(a)(1) |
| Risk based access | AC-3, SI-4 | A.8.5, A.8.16 | 164.308(a)(1)(ii)(D) |
| SSO and group based app access | AC-2, IA-2 | A.5.15, A.5.16 | 164.308(a)(4) |
| Provisioning, joiner mover leaver | AC-2, PS-4, PS-5 | A.5.16, A.5.18, A.6.5 | 164.308(a)(3)(ii)(C) |
| Role matrix and PIM | AC-6 | A.8.2 | 164.308(a)(4) |
| Separation of duties | AC-5 | A.5.3 | 164.308(a)(3)(i) |
| Access reviews | AC-2 | A.5.18 | 164.308(a)(4)(ii)(C) |
| Emergency access | CP-2, AC-2 | A.5.29 | 164.312(a)(2)(ii) |
| Sign in and activation logging | AU-6, AU-12 | A.8.15, A.8.16 | 164.312(b) |

## Zero Trust principles

| Principle | Where it shows up |
|---|---|
| Verify explicitly | MFA on every user, risk and device checks on each sign in |
| Use least privilege access | Eligible roles, short activation windows, reviews that default to deny |
| Assume breach | Legacy protocols blocked, emergency account alerts, separation of duties checks |
