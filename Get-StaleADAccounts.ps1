<#
.SYNOPSIS
    Reports enabled AD user accounts that have not logged on for N days.

.PARAMETER DaysInactive
    Number of days without logon to be considered stale. Default 90.

.PARAMETER OutputPath
    CSV report path. Default: .\StaleADAccounts_<date>.csv

.PARAMETER SearchBase
    Optional OU distinguished name to limit the search.

.EXAMPLE
    .\Get-StaleADAccounts.ps1 -DaysInactive 60
#>
[CmdletBinding()]
param(
    [int]$DaysInactive = 90,
    [string]$OutputPath = ".\StaleADAccounts_$(Get-Date -Format yyyyMMdd).csv",
    [string]$SearchBase
)

Import-Module ActiveDirectory -ErrorAction Stop

$searchParams = @{
    AccountInactive = $true
    TimeSpan        = (New-TimeSpan -Days $DaysInactive)
    UsersOnly       = $true
}
if ($SearchBase) { $searchParams.SearchBase = $SearchBase }

$stale = Search-ADAccount @searchParams |
    Where-Object { $_.Enabled } |
    ForEach-Object {
        $u = Get-ADUser $_.DistinguishedName -Properties Department, Title, LastLogonDate, Created
        [pscustomobject]@{
            Username      = $u.SamAccountName
            Name          = $u.Name
            Department    = $u.Department
            Title         = $u.Title
            LastLogonDate = $u.LastLogonDate
            Created       = $u.Created
            OU            = ($u.DistinguishedName -replace '^CN=[^,]+,', '')
        }
    } | Sort-Object LastLogonDate

$stale | Export-Csv -Path $OutputPath -NoTypeInformation
Write-Host "Found $(@($stale).Count) stale account(s). Report saved to: $OutputPath"
