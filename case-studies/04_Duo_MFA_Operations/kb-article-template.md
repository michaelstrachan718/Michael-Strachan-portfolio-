# Knowledge base article template

[Back to case study](README.md)

A fictional example in the format I used.

## Title: User gets no push notification after getting a new phone

**Applies to:** Service desk, Level 1 and 2

**Symptom:** The user can sign in with a password but never receives the push on the new phone.

**Cause:** The MFA account is still tied to the old phone.

**Fix**

1. Confirm who the user is with the approved identity check.
2. In the admin console, find the user and remove the old phone.
3. Send an activation link to the new phone.
4. Have the user approve a test push.

**Escalate when:** The identity check fails, or the user reports pushes they did not start. Treat that as a possible account takeover and send it to information security right away.

**Source:** Internal case history and vendor guidance.
