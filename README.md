# AD Automation with PowerShell

Practical PowerShell scripts for day-to-day **Active Directory** administration: bulk user creation, stale-account reporting and user offboarding.

Based on real admin workflows I handle in enterprise multi-site environments. All names, domains and OUs in this repo are **sample values**.

## Scripts

| Script | Purpose |
|---|---|
| `New-BulkADUsers.ps1` | Create many AD users from a CSV (supports `-WhatIf`) |
| `Get-StaleADAccounts.ps1` | Report enabled accounts inactive for N days (CSV export) |
| `Disable-ADUserOffboarding.ps1` | Disable, strip groups, move to Disabled OU, log previous groups |
| `users-sample.csv` | Sample input for bulk creation |

## Requirements

- Windows PowerShell 5.1 or PowerShell 7 (Windows)
- RSAT: Active Directory module (`Install-WindowsFeature RSAT-AD-PowerShell` on a server)
- Permissions to create/modify users in the target OUs

## Usage

### 1. Bulk create users
```powershell
$pwd = Read-Host "Initial password" -AsSecureString
# Preview first
.\New-BulkADUsers.ps1 -CsvPath .\users-sample.csv -InitialPassword $pwd -UpnSuffix example.local -WhatIf
# Run for real
.\New-BulkADUsers.ps1 -CsvPath .\users-sample.csv -InitialPassword $pwd -UpnSuffix example.local
```

### 2. Stale account report
```powershell
.\Get-StaleADAccounts.ps1 -DaysInactive 90
```

### 3. Offboard a user
```powershell
.\Disable-ADUserOffboarding.ps1 -Username jdoe -DisabledOU "OU=Disabled,DC=example,DC=local" -WhatIf
```

## Design notes

- `-WhatIf` support on every script that changes AD, so changes can be reviewed first.
- Users are forced to change password at first logon.
- Existing users are skipped, not overwritten.
- Group memberships are recorded in the account description before removal, for audit.

## Disclaimer

Test in a lab or non-production OU first. Use at your own risk.

## Author

**Sachin Mishra**: Senior IT Infrastructure & Cloud Operations Engineer
[LinkedIn](https://linkedin.com/in/sachin-mishra-4a4944108)
