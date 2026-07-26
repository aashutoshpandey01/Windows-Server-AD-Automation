# ==========================================
# Bulk Active Directory User Creation
# ==========================================

Import-Module ActiveDirectory

$users = Import-Csv "C:\AdminAutomation\scripts\users.csv"

$domain = Get-ADDomain
$defaultPassword = ConvertTo-SecureString "TempPassword@123" -AsPlainText -Force

foreach ($user in $users) {

    $displayName = "$($user.FirstName) $($user.LastName)"

    $existingUser = Get-ADUser `
        -Filter "SamAccountName -eq '$($user.Username)'" `
        -ErrorAction SilentlyContinue

    if ($existingUser) {

        Write-Host "$displayName already exists" -ForegroundColor Yellow

    }
    else {

        New-ADUser `
            -Name $displayName `
            -GivenName $user.FirstName `
            -Surname $user.LastName `
            -SamAccountName $user.Username `
            -UserPrincipalName "$($user.Username)@$($domain.DNSRoot)" `
            -Department $user.Department `
            -AccountPassword $defaultPassword `
            -Enabled $true `
            -ChangePasswordAtLogon $true

        Write-Host "$displayName created successfully" -ForegroundColor Green
    }
}