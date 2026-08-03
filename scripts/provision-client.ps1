# provision-client.ps1
# Joins this Windows 10/11 machine to the corp.local domain.
# Run as Administrator. Assumes DC01 is already up and reachable (192.168.56.10).

$DomainName = "corp.local"
$DCIp = "192.168.56.10"

# Point DNS at the DC so domain join can resolve it
Get-NetAdapter | Get-NetIPConfiguration | ForEach-Object {
    Set-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -ServerAddresses $DCIp
}

$cred = Get-Credential -Message "Enter corp.local domain admin credentials"
Add-Computer -DomainName $DomainName -Credential $cred -Restart -Force
