<#
.SYNOPSIS
    Finds users who hold two entitlements that should never belong to the same person.
.DESCRIPTION
    Works offline on CSV files, so anyone can run it without a tenant.
.EXAMPLE
    ./Find-SodConflicts.ps1
.EXAMPLE
    ./Find-SodConflicts.ps1 -EntitlementPath ./export.csv -FailOnHigh
#>
[CmdletBinding()]
param(
    [string]$RulePath = "$PSScriptRoot/../config/sod-rules.csv",
    [string]$EntitlementPath = "$PSScriptRoot/../config/sample-entitlements.csv",
    [switch]$FailOnHigh
)

$ErrorActionPreference = 'Stop'
$rules = Import-Csv $RulePath
$conflicts = foreach ($person in Import-Csv $EntitlementPath | Group-Object User) {
    $held = $person.Group.Entitlement
    foreach ($rule in $rules) {
        if ($rule.EntitlementA -in $held -and $rule.EntitlementB -in $held) {
            [pscustomobject]@{
                Severity = $rule.Severity
                RuleId   = $rule.RuleId
                User     = $person.Name
                Conflict = "$($rule.EntitlementA) + $($rule.EntitlementB)"
                Risk     = $rule.Risk
            }
        }
    }
}
$conflicts | Sort-Object Severity, RuleId, User

if ($FailOnHigh -and @($conflicts | Where-Object Severity -EQ 'High').Count -gt 0) {
    throw 'High severity separation of duties conflicts were found.'
}
