# Quarterly release checklist

[Back to case study](README.md)

A template showing the gate every app change had to pass. Nothing ships in the quarterly release unless every box is checked.

## Request

- [ ] App owner and backup contact named
- [ ] Version, vendor source and reason for the change written down
- [ ] Users or groups in scope listed

## Build

- [ ] Package built through AutoPkg from the vendor's source
- [ ] Package definition committed to the Git repository with a clear message
- [ ] Code signature and installer checked

## Test

- [ ] Installed on a sandbox Mac running the current fleet macOS version
- [ ] App owner signs off that it works
- [ ] Clinical workflows that use the app tested by a super user
- [ ] Removal or rollback tested

## Release

- [ ] Change control record approved
- [ ] Support team told what changed and how to help
- [ ] Rolled out in waves, starting with the pilot group

**Missed the date?** The request moves to the next quarterly release.
