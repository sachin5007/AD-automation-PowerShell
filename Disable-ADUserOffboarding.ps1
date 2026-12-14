<#
.SYNOPSIS
    Offboards an AD user: disables the account, removes group memberships,
    moves to a Disabled OU and stamps the description.

.EXAMPLE
    .\Disable-ADUserOffboarding.ps1 -Username jdoe -DisabledOU "OU=Disabled,DC=example,DC=local" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)][string]$Username,
    [Parameter(Mandatory)][string]$DisabledOU
)

Import-Module ActiveDirectory -ErrorAction Stop

$user = Get-ADUser -Identity $Username -Properties MemberOf, Description -ErrorAction Stop

if ($PSCmdlet.ShouldProcess($Username, "Offboard user")) {
    # Save group list for audit before removing
    $groups = $user.MemberOf | ForEach-Object { (Get-ADGroup $_).Name }
    $stamp  = "Disabled $(Get-Date -Format yyyy-MM-dd) | Groups: $($groups -join ', ')"

    Disable-ADAccount -Identity $user
    Set-ADUser -Identity $user -Description $stamp

    foreach ($g in $user.MemberOf) {
        Remove-ADGroupMember -Identity $g -Members $user -Confirm:$false
    }

    Move-ADObject -Identity $user.DistinguishedName -TargetPath $DisabledOU
    Write-Host "Offboarded: $Username" -ForegroundColor Yellow
}
