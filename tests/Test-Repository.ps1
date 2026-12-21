<#
.SYNOPSIS
    Quality gate for this repo. Needs no tenant and no extra modules.
.DESCRIPTION
    Fails when a script does not parse, a JSON or CSV file is invalid, a Conditional Access policy
    breaks a safety rule, or a link in a Markdown file points to a missing file.
#>
[CmdletBinding()]
param()

$root = (Resolve-Path "$PSScriptRoot/..").Path
$problems = [System.Collections.Generic.List[string]]::new()
$checks = 0

foreach ($file in Get-ChildItem $root -Recurse -Include *.ps1, *.psm1) {
    $checks++; $errors = $null
    [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$null, [ref]$errors) | Out-Null
    foreach ($e in $errors) { $problems.Add("$($file.Name): $($e.Message)") }
}
foreach ($file in Get-ChildItem $root -Recurse -Include *.json) {
    $checks++
    try { Get-Content $file -Raw | ConvertFrom-Json | Out-Null } catch { $problems.Add("$($file.Name): invalid JSON") }
}
foreach ($file in Get-ChildItem $root -Recurse -Include *.csv) {
    $checks++
    if (@(Import-Csv $file).Count -eq 0) { $problems.Add("$($file.Name): no rows") }
}

# Safety rules for every Conditional Access policy.
$names = @()
foreach ($file in Get-ChildItem "$root/01_Project_Zero_Trust/policies/*.json") {
    $checks++
    $policy = Get-Content $file -Raw | ConvertFrom-Json -AsHashtable
    $names += $policy.displayName
    if ($policy.state -ne 'enabledForReportingButNotEnforced') { $problems.Add("$($file.Name): must start in report only mode") }
    if ($policy.conditions.users.excludeGroups -notcontains '{{BREAKGLASS_GROUP_ID}}') { $problems.Add("$($file.Name): must exclude the break glass group") }
    if ($policy.displayName -notmatch '^CA\d{3}: ') { $problems.Add("$($file.Name): name must start with a CA number") }
}
if (@($names | Select-Object -Unique).Count -ne $names.Count) { $problems.Add('Two policies share the same name') }

# The sample data has three known conflicts, so the detector must find exactly three.
$checks++
$found = @(& "$root/03_Project_RBAC_Governance/scripts/Find-SodConflicts.ps1").Count
if ($found -ne 3) { $problems.Add("Find-SodConflicts.ps1: expected 3 conflicts, found $found") }

foreach ($file in Get-ChildItem $root -Recurse -Include *.md) {
    foreach ($match in [regex]::Matches((Get-Content $file -Raw), '\]\((?!https?:|#|mailto:|\.\./\.\./actions)([^)#\s]+)')) {
        $checks++
        $path = Join-Path $file.DirectoryName $match.Groups[1].Value
        if (-not (Test-Path $path)) { $problems.Add("$($file.Name): broken link $($match.Groups[1].Value)") }
    }
}

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Output "FAIL  $_" }
    throw "$($problems.Count) problem(s) found."
}
Write-Output "PASS  $checks checks"
