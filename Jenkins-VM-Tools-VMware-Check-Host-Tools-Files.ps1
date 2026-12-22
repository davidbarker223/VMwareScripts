param($vcenters, $username, $password, $email, $from, $smtpserver)

$Date=(Get-Date -Format yyyy-MM-dd_HH-mm)

$ReportExport = "$env:WORKSPACE\VMware-Check-Host-Tools-Files-Report"

#Works with VMware.PowerCLI 12/13 and VCF.PowerCLI 9.x
Import-Module VMware.VimAutomation.Core -ErrorAction Stop

$VCSServers = $vcenters
$VCSServers = $VCSServers.Split(',')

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

if ($email -and -not ($from -and $smtpserver)) {
    Write-Warning "Report email not sent: set the from and smtpserver parameters"
}
if ($email -and $from -and $smtpserver){
    try {
        Send-MailMessage -To $email -From $from -Subject "VMware-Check-Host-Tools-Files-Report-$Date" -Attachments "$ReportExport\VMware-Check-Host-Tools-Files-Report-$Date.txt" -SmtpServer $smtpserver -Port 25 -WarningAction Ignore -ErrorAction Stop
    }
    catch {
        Write-Host "FAILED to send report email: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}
