<#
.SYNOPSIS
    Onboards a SAML application: creates it, configures SSO, issues a signing certificate and assigns a group.
.DESCRIPTION
    Assignment is required, so nobody can sign in until their group is assigned.
    The defaults fit the Microsoft Entra SAML Toolkit, a public test service provider.
.EXAMPLE
    ./New-SamlEnterpriseApp.ps1 -DisplayName 'SAML Toolkit Lab' `
        -EntityId 'https://samltoolkit.azurewebsites.net' `
        -ReplyUrl 'https://samltoolkit.azurewebsites.net/SAML/Consume' `
        -SignOnUrl 'https://samltoolkit.azurewebsites.net/' `
        -GroupName 'SG-APP-SamlToolkit-Users' -NotificationEmail 'iam-team@contosohealthlab.onmicrosoft.com'
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$DisplayName,
    [Parameter(Mandatory)][string]$EntityId,
    [Parameter(Mandatory)][ValidatePattern('^https://')][string]$ReplyUrl,
    [ValidatePattern('^https://')][string]$SignOnUrl,
    [Parameter(Mandatory)][string]$GroupName,
    [Parameter(Mandatory)][string]$NotificationEmail,
    [ValidateRange(1, 3)][int]$CertificateYears = 1
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSScriptRoot/../../shared/IamLab.psm1" -Force
Connect-IamLab -Scopes 'Application.ReadWrite.All', 'AppRoleAssignment.ReadWrite.All', 'Group.Read.All'

$group = Get-IamGroup -DisplayName $GroupName
if (-not $group) { throw "Group '$GroupName' was not found." }

$filter = [uri]::EscapeDataString("displayName eq '$($DisplayName.Replace("'", "''"))'")
if (@(Get-IamGraphCollection -Path "/servicePrincipals?`$filter=$filter").Count -gt 0) {
    throw "An application named '$DisplayName' already exists."
}
if (-not $PSCmdlet.ShouldProcess($DisplayName, 'Create SAML enterprise application')) { return }

# This template ID is the built in "create your own application" (non gallery) template.
$app = Invoke-IamGraph -Method POST -Path '/applicationTemplates/8adf8e6e-67b2-4cf2-a259-e3dc5476c621/instantiate' -Body @{
    displayName = $DisplayName
}
$appObjectId = $app.application.id
$spId = $app.servicePrincipal.id

# New objects take a few seconds to replicate, so the first update is retried.
$spSettings = @{
    preferredSingleSignOnMode  = 'saml'
    appRoleAssignmentRequired  = $true
    notificationEmailAddresses = @($NotificationEmail)
}
if ($SignOnUrl) { $spSettings.loginUrl = $SignOnUrl }
for ($attempt = 1; ; $attempt++) {
    try {
        Invoke-IamGraph -Method PATCH -Path "/servicePrincipals/$spId" -Body $spSettings | Out-Null
        break
    }
    catch {
        if ($attempt -ge 6) { throw }
        Start-Sleep -Seconds (5 * $attempt)
    }
}

Invoke-IamGraph -Method PATCH -Path "/applications/$appObjectId" -Body @{
    identifierUris = @($EntityId)
    web            = @{ redirectUris = @($ReplyUrl) }
} | Out-Null

$certificate = Invoke-IamGraph -Method POST -Path "/servicePrincipals/$spId/addTokenSigningCertificate" -Body @{
    displayName = "CN=$DisplayName SAML Signing"
    endDateTime = (Get-Date).ToUniversalTime().AddYears($CertificateYears).ToString('yyyy-MM-ddTHH:mm:ssZ')
}
Invoke-IamGraph -Method PATCH -Path "/servicePrincipals/$spId" -Body @{
    preferredTokenSigningKeyThumbprint = $certificate.thumbprint
} | Out-Null

$sp = Invoke-IamGraph -Path "/servicePrincipals/$spId"
$role = $sp.appRoles | Where-Object { $_.isEnabled -and $_.displayName -eq 'User' } | Select-Object -First 1
$roleId = if ($role) { $role.id } else { [guid]::Empty.ToString() }
Invoke-IamGraph -Method POST -Path "/servicePrincipals/$spId/appRoleAssignedTo" -Body @{
    principalId = $group.id
    resourceId  = $spId
    appRoleId   = $roleId
} | Out-Null

$tenantId = (Get-MgContext).TenantId
[pscustomobject]@{
    Application        = $DisplayName
    AppId              = $sp.appId
    AssignedGroup      = $GroupName
    IdpEntityId        = "https://sts.windows.net/$tenantId/"
    IdpLoginUrl        = "https://login.microsoftonline.com/$tenantId/saml2"
    MetadataUrl        = "https://login.microsoftonline.com/$tenantId/federationmetadata/2007-06/federationmetadata.xml?appid=$($sp.appId)"
    CertificateExpires = $certificate.endDateTime
}
