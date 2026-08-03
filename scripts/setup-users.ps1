# setup-users.ps1
# Populates corp.local with sample users and DELIBERATE misconfigurations
# so the lab has real attack paths to find. Run on DC01 after promotion.

Import-Module ActiveDirectory

$Password = ConvertTo-SecureString "Passw0rd!23" -AsPlainText -Force

# --- Regular employees ---
$employees = @("alice.jones","bob.smith","carla.diaz","dave.lee","erin.patel")
foreach ($u in $employees) {
    New-ADUser -Name $u -SamAccountName $u -UserPrincipalName "$u@corp.local" `
        -Path "OU=Employees,DC=corp,DC=local" -AccountPassword $Password -Enabled $true
}

# --- Service account vulnerable to Kerberoasting ---
# (has an SPN set + weak password)
New-ADUser -Name "svc-sql" -SamAccountName "svc-sql" -UserPrincipalName "svc-sql@corp.local" `
    -Path "OU=Servers,DC=corp,DC=local" -AccountPassword $Password -Enabled $true
setspn -A MSSQLSvc/dc01.corp.local:1433 svc-sql

# --- Account vulnerable to AS-REP Roasting ---
New-ADUser -Name "svc-legacy" -SamAccountName "svc-legacy" -UserPrincipalName "svc-legacy@corp.local" `
    -Path "OU=Servers,DC=corp,DC=local" -AccountPassword $Password -Enabled $true
Set-ADAccountControl -Identity "svc-legacy" -DoesNotRequirePreAuth $true

# --- User with dangerous ACL (GenericAll) over another user - for BloodHound ACL abuse demo ---
New-ADUser -Name "helpdesk.tom" -SamAccountName "helpdesk.tom" -UserPrincipalName "helpdesk.tom@corp.local" `
    -Path "OU=Employees,DC=corp,DC=local" -AccountPassword $Password -Enabled $true

$target = Get-ADUser "alice.jones"
$grantee = Get-ADUser "helpdesk.tom"
$acl = Get-Acl "AD:\$($target.DistinguishedName)"
$sid = New-Object System.Security.Principal.SecurityIdentifier $grantee.SID
$rule = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
    $sid, "GenericAll", "Allow"
)
$acl.AddAccessRule($rule)
Set-Acl "AD:\$($target.DistinguishedName)" $acl

Write-Host "User setup complete. Attack surface seeded: Kerberoasting, AS-REP Roasting, ACL abuse."
