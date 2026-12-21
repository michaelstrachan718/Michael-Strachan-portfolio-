# CyberArk support runbook

[Back to case study](README.md)

Written for this portfolio. Fictional names, no real configuration.

## Password does not work

1. Confirm the user is signing in to the right system with the right account.
2. Check whether the account shows as out of sync in the vault.
3. **Reconcile the account.** CyberArk uses the reconcile account to set a new password on the system and store it in the vault, so both match again.
4. Have the user check out the password again and test.
5. If it happens again, find out who changed the password outside CyberArk and stop it at the source.

## Cannot check out a password

1. Confirm the user is a member of the safe that holds the account.
2. Check whether someone else already has the account checked out.
3. Confirm any required approval or reason was entered.
4. If membership is missing, send it through the normal access request, never add it by hand on a call.

## Session does not open

1. Confirm the target system is up and reachable.
2. Check the account status in the vault.
3. Reconcile the account if the password is out of sync.
4. Escalate to the platform owner if the connection component is failing.

## Break glass account used

1. Confirm the emergency and who approved it.
2. Record the time, the person and the reason.
3. After the emergency, review what was done with the account.
