param($vcenters, $username, $password, $email, $from, $smtpserver)

$Date=(Get-Date -Format yyyy-MM-dd_HH-mm)

$ReportExport = "$env:WORKSPACE\VMware-Tools-Mount-Report"

Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force
Import-PowerCLICore

$VCSServers = ConvertTo-NameList $vcenters -Comma

Start-Transcript -path "$ReportExport\VMware-Tools-Mount-Report-$Date.txt" -append


foreach ($VCSServer in $VCSServers) {
    write-host '****************************************' -ForegroundColor Cyan
    write-host
    write-host "Connecting to $VCSServer vCenter" -foregroundcolor Green

    connect-viserver $VCSServer -user $username -password $password -WarningAction SilentlyContinue

    Start-Sleep 5

    Write-Host "Checking for VMware Tools Mounts on VMs in vCenter $VCSServer...." -foregroundcolor Yellow
    Get-VM -Server $VCSServer | Get-CDDrive | Where-Object{$_.IsoPath -match "vmware/isoimages"} | Select-Object Parent,IsoPath,ParentId | Format-Table -AutoSize

    
    Disconnect-viserver -Server $VCSServer -Force -Confirm:$false
}

Stop-Transcript
if (-not (Send-JobReport -To $email -From $from -SmtpServer $smtpserver -Subject "VMware-Tools-Mount-Report-$Date" -Attachment "$ReportExport\VMware-Tools-Mount-Report-$Date.txt")) {
    exit 1
}
