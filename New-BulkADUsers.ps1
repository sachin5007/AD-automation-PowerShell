<#
.SYNOPSIS
    Creates Active Directory users in bulk from a CSV file.

.DESCRIPTION
    Reads a CSV (FirstName, LastName, Username, Department, Title, OU) and creates
    each user with a common initial password. Users must change password at first logon.
    Supports -WhatIf so you can preview changes safely before running for real.

.PARAMETER CsvPath
    Path to the input CSV file.

.PARAMETER InitialPassword
    Initial password as a SecureString.

.PARAMETER UpnSuffix
    UPN suffix, e.g. example.local

.EXAMPLE
    $pwd = Read-Host "Initial password" -AsSecureString
    .\New-BulkADUsers.ps1 -CsvPath .\users-sample.csv -InitialPassword $pwd -UpnSuffix example.local -WhatIf

.NOTES
    Requires the ActiveDirectory module (RSAT) and rights to create users in the target OU.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)][string]$CsvPath,
    [Parameter(Mandatory)][securestring]$InitialPassword,
    [Parameter(Mandatory)][string]$UpnSuffix
)

Import-Module ActiveDirectory -ErrorAction Stop

$users   = Import-Csv -Path $CsvPath
$created = 0; $skipped = 0; $failed = 0

foreach ($u in $users) {
    $sam = $u.Username.Trim()

    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Warning "User '$sam' already exists. Skipping."
        $skipped++
        continue
    }

    $params = @{
        Name                  = "$($u.FirstName) $($u.LastName)"
        GivenName             = $u.FirstName
        Surname               = $u.LastName
        SamAccountName        = $sam
        UserPrincipalName     = "$sam@$UpnSuffix"
        Department            = $u.Department
        Title                 = $u.Title
        Path                  = $u.OU
        AccountPassword       = $InitialPassword
        ChangePasswordAtLogon = $true
        Enabled               = $true
    }

    try {
        if ($PSCmdlet.ShouldProcess($sam, "Create AD user")) {
            New-ADUser @params
            Write-Host "Created: $sam" -ForegroundColor Green
            $created++
        }
    }
    catch {
        Write-Error "Failed to create '$sam': $($_.Exception.Message)"
        $failed++
    }
}

Write-Host "`nSummary: Created=$created  Skipped=$skipped  Failed=$failed"
