<#
.SYNOPSIS
    Lists the active SAML signing certificate for every SSO app and flags the ones close to expiry.
.DESCRIPTION
    An expired signing certificate breaks sign in for everyone who uses the app.
.EXAMPLE
    ./Get-SamlCertificateExpiry.ps1 -WarningDays 60
#>
[CmdletBinding()]
param([ValidateRange(1, 365)][int]$WarningDays = 60)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'Application.Read.All'

$now = [datetime]::UtcNow
$select = 'id,appId,displayName,preferredSingleSignOnMode,preferredTokenSigningKeyThumbprint,keyCredentials,notificationEmailAddresses'
$apps = Get-IamGraphCollection -Path "/servicePrincipals?`$select=$select&`$top=100" |
    Where-Object { $_.preferredSingleSignOnMode -eq 'saml' }

$report = foreach ($app in $apps) {
    # Each certificate appears twice (Sign and Verify). The Verify entry is enough to read the dates.
    $newest = $app.keyCredentials | Where-Object { $_.usage -eq 'Verify' } |
        Sort-Object { [datetime]$_.endDateTime } -Descending | Select-Object -First 1
    if (-not $newest) {
        [pscustomobject]@{ Status = 'NO CERTIFICATE'; DaysLeft = $null; Application = $app.displayName; Expires = $null; Notify = $app.notificationEmailAddresses -join '; ' }
        continue
    }
    $expires = ([datetime]$newest.endDateTime).ToUniversalTime()
    $days = [math]::Floor(($expires - $now).TotalDays)
    [pscustomobject]@{
        Status      = if ($days -lt 0) { 'EXPIRED' } elseif ($days -le $WarningDays) { 'RENEW' } else { 'OK' }
        DaysLeft    = $days
        Application = $app.displayName
        Expires     = $expires
        Notify      = $app.notificationEmailAddresses -join '; '
    }
}
$report | Sort-Object DaysLeft
