<#
.SYNOPSIS
    Shows who is ready for MFA enforcement and who would be blocked or interrupted.
.DESCRIPTION
    Run this before any policy moves from report only to on. Admins without a phishing
    resistant method are the first people to fix, because CA001 would lock them out.
.EXAMPLE
    ./Get-MfaReadiness.ps1 -OutputPath ./mfa-readiness.csv
#>
[CmdletBinding()]
param([string]$OutputPath)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'AuditLog.Read.All'

# Covers FIDO2 keys, passkeys, Windows Hello for Business and multifactor certificates.
$phishingResistant = 'fido2|passKey|windowsHello|x509CertificateMultiFactor'

$report = foreach ($user in Get-IamGraphCollection -Path '/reports/authenticationMethods/userRegistrationDetails') {
    $strong = @($user.methodsRegistered | Where-Object { $_ -match $phishingResistant })
    $status = if ($user.isAdmin -and $strong.Count -eq 0) { 'BLOCKER: admin needs a phishing resistant method' }
        elseif (-not $user.isMfaCapable) { 'ACTION: user must register for MFA' }
        else { 'READY' }
    [pscustomobject]@{
        User              = $user.userPrincipalName
        IsAdmin           = $user.isAdmin
        MfaCapable        = $user.isMfaCapable
        PhishingResistant = $strong.Count -gt 0
        Methods           = $user.methodsRegistered -join '; '
        Status            = $status
    }
}

# Blockers first, then actions, then users who are ready.
$report = $report | Sort-Object { ('BLOCKER', 'ACTION', 'READY').IndexOf(($_.Status -split ':')[0]) }, User
if ($OutputPath) { $report | Export-Csv $OutputPath -NoTypeInformation }
$report
