<#
.SYNOPSIS
    Creates the fictional Contoso Health groups and users used by all three projects.
.DESCRIPTION
    Safe to run more than once. Existing groups and users are left alone.
    Each user gets a random password that is never shown or stored. To sign in as a
    lab user, reset the password or issue a Temporary Access Pass in the admin center.
.EXAMPLE
    ./New-LabEnvironment.ps1 -TenantDomain contosohealthlab.onmicrosoft.com -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][string]$TenantDomain)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/IamLab.psm1" -Force
Connect-IamLab -Scopes 'Group.ReadWrite.All', 'User.ReadWrite.All', 'RoleManagement.ReadWrite.Directory'

$dataFolder = Join-Path $PSScriptRoot '../data'
$groupIds = @{}

foreach ($row in Import-Csv (Join-Path $dataFolder 'lab-groups.csv')) {
    $group = Get-IamGroup -DisplayName $row.DisplayName
    if (-not $group -and $PSCmdlet.ShouldProcess($row.DisplayName, 'Create group')) {
        $group = Invoke-IamGraph -Method POST -Path '/groups' -Body @{
            displayName        = $row.DisplayName
            description        = $row.Description
            mailEnabled        = $false
            mailNickname       = $row.DisplayName
            securityEnabled    = $true
            isAssignableToRole = [bool]::Parse($row.RoleAssignable)
        }
        Write-Information "Created group $($row.DisplayName)" -InformationAction Continue
    }
    if ($group) { $groupIds[$row.DisplayName] = $group.id }
}

foreach ($row in Import-Csv (Join-Path $dataFolder 'lab-users.csv')) {
    $upn = "$($row.MailNickname)@$TenantDomain"
    $filter = [uri]::EscapeDataString("userPrincipalName eq '$upn'")
    if (@(Get-IamGraphCollection -Path "/users?`$filter=$filter").Count -gt 0) { continue }
    if (-not $PSCmdlet.ShouldProcess($upn, 'Create user and add to groups')) { continue }

    $bytes = [byte[]]::new(24)
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
    $user = Invoke-IamGraph -Method POST -Path '/users' -Body @{
        accountEnabled    = $true
        displayName       = $row.DisplayName
        mailNickname      = $row.MailNickname
        userPrincipalName = $upn
        department        = $row.Department
        jobTitle          = $row.JobTitle
        usageLocation     = 'US'
        passwordProfile   = @{
            password                      = [Convert]::ToBase64String($bytes) + 'aA1!'
            forceChangePasswordNextSignIn = $true
        }
    }
    foreach ($name in $row.Groups -split ';') {
        Invoke-IamGraph -Method POST -Path "/groups/$($groupIds[$name])/members/`$ref" -Body @{
            '@odata.id' = "https://graph.microsoft.com/v1.0/directoryObjects/$($user.id)"
        } | Out-Null
    }
    Write-Information "Created user $upn" -InformationAction Continue
}
