Connect-MgGraph -Scopes "User.Read.All","UserAuthenticationMethod.Read.All"

$timestamp = Get-Date -Format "yyyy-MM-dd_HHmm"

$users = Get-MgUser -All -Property DisplayName,UserPrincipalName,AccountEnabled,UserType |
    Where-Object {
        $_.AccountEnabled -eq $true -and
        $_.UserType -eq "Member" -and
        $_.UserPrincipalName
    } |
    Select-Object DisplayName,UserPrincipalName

$results = foreach ($user in $users) {
    try {
        $methods = Get-MgUserAuthenticationMethod -UserId $user.UserPrincipalName

        $methodTypes = $methods | ForEach-Object {
            $_.AdditionalProperties['@odata.type']
        }

        $cleanMethods = $methodTypes | ForEach-Object {
            $_ -replace '#microsoft.graph.', ''
        }

        $mfaCapableMethods = $cleanMethods | Where-Object {
            $_ -in @(
                'phoneAuthenticationMethod',
                'fido2AuthenticationMethod',
                'microsoftAuthenticatorAuthenticationMethod',
                'softwareOathAuthenticationMethod',
                'temporaryAccessPassAuthenticationMethod',
                'windowsHelloForBusinessAuthenticationMethod'
            )
        }

        if (-not $cleanMethods -or $cleanMethods.Count -eq 0) {
            $methodStatus = 'No Methods Returned'
            $mfaCapable = 'No'
        }
        elseif ($mfaCapableMethods.Count -gt 0) {
            $methodStatus = 'Has MFA-Capable Method'
            $mfaCapable = 'Yes'
        }
        elseif ($cleanMethods -contains 'emailAuthenticationMethod') {
            $methodStatus = 'Password + Email Only'
            $mfaCapable = 'No'
        }
        elseif ($cleanMethods -contains 'passwordAuthenticationMethod') {
            $methodStatus = 'Password Only'
            $mfaCapable = 'No'
        }
        else {
            $methodStatus = 'Other Method Present'
            $mfaCapable = 'Unknown'
        }

        [pscustomobject]@{
            DisplayName       = $user.DisplayName
            UserPrincipalName = $user.UserPrincipalName
            MethodCount       = $cleanMethods.Count
            MethodsFound      = if ($cleanMethods) { $cleanMethods -join ', ' } else { 'None returned' }
            MethodStatus      = $methodStatus
            MfaCapable        = $mfaCapable
        }
    }
    catch {
        [pscustomobject]@{
            DisplayName       = $user.DisplayName
            UserPrincipalName = $user.UserPrincipalName
            MethodCount       = ''
            MethodsFound      = "ERROR: $($_.Exception.Message)"
            MethodStatus      = 'Error'
            MfaCapable        = 'Error'
        }
    }
}

$results = $results | Sort-Object DisplayName

$results | Format-Table -AutoSize

$csvPath = ".\mfa-method-report_$timestamp.csv"
$results | Export-Csv -Path $csvPath -NoTypeInformation

$totalUsers = $results.Count
$passwordOnly = ($results | Where-Object { $_.MethodStatus -eq 'Password Only' }).Count
$passwordEmailOnly = ($results | Where-Object { $_.MethodStatus -eq 'Password + Email Only' }).Count
$mfaCapableCount = ($results | Where-Object { $_.MethodStatus -eq 'Has MFA-Capable Method' }).Count
$errors = ($results | Where-Object { $_.MethodStatus -eq 'Error' }).Count

Write-Host ""
Write-Host "Summary"
Write-Host "-------"
Write-Host "Total Users Checked: $totalUsers"
Write-Host "Password Only: $passwordOnly"
Write-Host "Password + Email Only: $passwordEmailOnly"
Write-Host "Has MFA-Capable Method: $mfaCapableCount"
Write-Host "Errors: $errors"
Write-Host ""
Write-Host "CSV saved to $csvPath"