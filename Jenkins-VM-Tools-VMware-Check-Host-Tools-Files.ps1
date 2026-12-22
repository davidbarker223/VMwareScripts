param($vcenters, $username, $password, $email, $from, $smtpserver)

$Date=(Get-Date -Format yyyy-MM-dd_HH-mm)

$ReportExport = "$env:WORKSPACE\VMware-Check-Host-Tools-Files-Report"

Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force
Import-PowerCLICore

$VCSServers = ConvertTo-NameList $vcenters -Comma

Start-Transcript -path "$ReportExport\VMware-Check-Host-Tools-Files-Report-$Date.txt" -append


foreach ($VCSServer in $VCSServers) {
    write-host '****************************************' -ForegroundColor Cyan
    write-host
    write-host "Connecting to $VCSServer vCenter" -foregroundcolor Green

    connect-viserver $VCSServer -user $username -password $password -WarningAction SilentlyContinue

    Start-Sleep 5

    write-host "Checking VMHost Adv Config in vCenter $VCSServer...." -foregroundcolor Yellow
    $VMwareHosts = Get-VMHost
    $advSettings = foreach ($VMwareHost in $VMwareHosts) { 
        $VMwareHost
        Get-AdvancedSetting -Entity $VMwareHost -Name UserVars.ProductLockerLocation
    }

    $advSettings | Select-Object Name,Value | Format-Table -AutoSize
    write-host "Check VMHost Adv Config in vCenter $VCSServer is as expected, then continue" -foregroundcolor Cyan

    Disconnect-viserver -Server $VCSServer -Force -Confirm:$false
}

Stop-Transcript

if (-not (Send-JobReport -To $email -From $from -SmtpServer $smtpserver -Subject "VMware-Check-Host-Tools-Files-Report-$Date" -Attachment "$ReportExport\VMware-Check-Host-Tools-Files-Report-$Date.txt")) {
    exit 1
}
