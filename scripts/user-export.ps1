Connect-MgGraph -Scopes "User.Read.All"

$timestamp = Get-Date -Format "yyyy-MM-dd_HHmm"

$users = Get-MgUser -All -Property DisplayName,UserPrincipalName,Mail,AccountEnabled,UserType,CreatedDateTime |
    Select-Object DisplayName,UserPrincipalName,Mail,AccountEnabled,UserType,CreatedDateTime |
    Sort-Object DisplayName

$users | Format-Table -AutoSize

$csvPath = ".\user-export_$timestamp.csv"
$users | Export-Csv -Path $csvPath -NoTypeInformation

Write-Host "CSV saved to $csvPath"
Write-Host "Total Users Exported: $($users.Count)"