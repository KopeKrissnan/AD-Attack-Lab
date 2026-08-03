# provision-dc.ps1
# Promotes this machine to a Domain Controller for corp.local
# Run as Administrator inside the Windows Server 2022 VM.

$DomainName = "corp.local"
$SafeModePassword = ConvertTo-SecureString "ChangeMe!12345" -AsPlainText -Force

Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

Import-Module ADDSDeployment

Install-ADDSForest `
    -DomainName $DomainName `
    -SafeModeAdministratorPassword $SafeModePassword `
    -InstallDNS `
    -Force

# --- Run after reboot (second pass) ---
# Create OUs
New-ADOrganizationalUnit -Name "Employees" -Path "DC=corp,DC=local"
New-ADOrganizationalUnit -Name "Servers"   -Path "DC=corp,DC=local"
New-ADOrganizationalUnit -Name "Admins"    -Path "DC=corp,DC=local"

# See scripts/setup-users.ps1 for populating fake users and
# deliberate misconfigurations (weak SPNs, ACL abuse targets, etc.)
