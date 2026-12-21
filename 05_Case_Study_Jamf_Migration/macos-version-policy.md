# macOS version policy

[Back to case study](README.md)

## Rules

1. **Security updates are never delayed by this policy.** Updates for the version the fleet is on are tested and deployed every month.
2. **Major upgrades wait.** A new major version is not approved until it has had several point releases and passed testing.
3. **Upgrades are blocked until approved.** Users cannot install a new major version on their own.

## Example

| New macOS | Fleet stays on | Fleet moves when new version reaches |
|---|---|---|
| macOS 12 | 11.x, with all security updates | 12.2.1, after testing |

## Monthly patch cycle

| Step | Who | How long |
|---|---|---|
| Test in the sandbox with clinical apps | Endpoint engineering | First week |
| Daily use by super users and app SMEs | Application teams | One month |
| Review feedback and decide | Endpoint engineering and app owners | End of month |
| Roll out in waves | Endpoint engineering | Following weeks |
