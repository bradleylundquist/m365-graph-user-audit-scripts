# Microsoft 365 Graph User Audit Scripts

Two PowerShell scripts built with Microsoft Graph PowerShell for user inventory and authentication method reporting in small Microsoft 365 / Entra environments.

---

## Scripts

### `user-export.ps1`
Connects to Microsoft Graph, pulls user account details, and exports a timestamped CSV.

**Fields exported:**
- DisplayName
- UserPrincipalName
- Mail
- AccountEnabled
- UserType
- CreatedDateTime

**Required scope:** `User.Read.All`

---

### `mfa-status-report.ps1`
Connects to Microsoft Graph, checks each enabled member user's registered authentication methods, classifies the results into readable statuses, exports a timestamped CSV, and prints a summary to the console.

**Output fields:**
- DisplayName
- UserPrincipalName
- MethodCount
- MethodsFound
- MethodStatus
- MfaCapable

**MethodStatus values:**
- `Password Only`
- `Password + Email Only`
- `Has MFA-Capable Method`
- `No Methods Returned`
- `Other Method Present`
- `Error`

**Required scopes:**
- `User.Read.All`
- `UserAuthenticationMethod.Read.All`

> **Note:** This script is a per-user authentication method inventory tool intended for smaller tenants without access to premium Entra reporting features. It is not a replacement for Microsoft's tenant-wide MFA registration reporting endpoint available in higher-tier licensing.

---

## Why I Built This

Many smaller Microsoft 365 tenants do not have access to premium Entra reporting. These scripts provide lightweight, Graph-based reporting for user inventory and registered authentication methods without requiring additional licensing.

Built as part of hands-on Microsoft 365, Entra, and PowerShell automation development.

---

## Lab Validation

- Admin account returned an MFA-capable method on first run
- Test users initially returned `Password Only` status
- After registering an MFA-capable method on a test account, the script output updated correctly on the next run

---

## Sample Output

See the [`sample-output/`](./sample-output/) folder for example CSVs (`user-export-sample.csv`, `mfa-status-report-sample.csv`) and the [`screenshots/`](./screenshots/) folder for terminal and CSV output examples.

---

## Skills Demonstrated

- Microsoft Graph PowerShell
- PowerShell scripting
- CSV reporting and timestamped output
- API response transformation and classification
- Authentication method reporting
- Microsoft 365 / Entra administrative automation

---

## Planned Improvements

- Filtering options (e.g., by department, license, account state)
- Guest user inclusion/exclusion toggle
- Summary export enhancements
- Premium-reporting version for tenants with the required Entra licensing

---

## Requirements

- [Microsoft Graph PowerShell SDK](https://learn.microsoft.com/en-us/powershell/microsoftgraph/installation)
- PowerShell 5.1+ or PowerShell 7+
- A Microsoft 365 tenant with appropriate admin permissions


