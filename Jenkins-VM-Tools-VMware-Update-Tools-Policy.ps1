param($vcenters, $username, $password, $email, $from, $smtpserver)

$Date=(Get-Date -Format yyyy-MM-dd_HH-mm)

$ReportExport = "$env:WORKSPACE\VMware-Tools-Config-Update-Report"

#Works with VMware.PowerCLI 12/13 and VCF.PowerCLI 9.x
Import-Module VMware.VimAutomation.Core -ErrorAction Stop

$VCSServers = $vcenters
$VCSServers = $VCSServers.Split(',')

Start-Transcript -path "$ReportExport\VMware-Tools-Config-Update-Report-$Date.txt" -append


foreach ($VCSServer in $VCSServers) {
    write-host '****************************************' -ForegroundColor Cyan
    write-host
    write-host "Connecting to $VCSServer vCenter" -foregroundcolor Green

    connect-viserver $VCSServer -user $username -password $password -WarningAction SilentlyContinue

    Start-Sleep 5

    #Collect VM info
    write-host "Collecting Config Info on VMs in vCenter $VCSServer...." -foregroundcolor Yellow
    $TargetVMs = Get-VM | Where-Object {$_.ExtensionData.Config.GuestFullName -match '^Microsoft Windows'}
    write-host "Collection Complete on VMs in vCenter $VCSServer" -foregroundcolor Green

    #Configure VM Tools policy
    write-host "Configuring VMware Tools Update Policy on VMs in vCenter $VCSServer...." -foregroundcolor Yellow
    foreach ($VM in $TargetVMs) {
        $VMConfigCheck = Get-VM -name $VM | Sort-Object | Get-View 
        
        if ($VMConfigCheck.Config.Tools.ToolsUpgradePolicy -notmatch "UpgradeAtPowerCycle") {
            $VMConfig = Get-View -VIObject $VM.Name 
            $vmConfigSpec = New-Object VMware.Vim.VirtualMachineConfigSpec 
            $vmConfigSpec.Tools = New-Object VMware.Vim.ToolsConfigInfo 
            $vmConfigSpec.Tools.ToolsUpgradePolicy = "UpgradeAtPowerCycle" 
            $VMConfig.ReconfigVM($vmConfigSpec)

        }
    }

    write-host "VMware Tools Policy Update Complete on VMs in vCenter $VCSServer" -foregroundcolor Green
    
    write-host "Collecting Updated Config Info on VMs in vCenter $VCSServer...." -foregroundcolor Yellow
    #VM Tools Config Check
    Get-VM | Sort-Object | Get-View | Select-Object -Property Name, @{N='ToolsUpgradePolicy';E={$_.Config.Tools.ToolsUpgradePolicy}}, @{N="Configured OS";E={$_.Config.GuestFullName}},  @{N="Running OS";E={$_.Guest.GuestFullName}} | Format-Table -AutoSize

    Disconnect-viserver -Server $VCSServer -Force -Confirm:$false

    write-host '****************************************' -ForegroundColor Green
    write-host
}

Stop-Transcript

if ($email -and -not ($from -and $smtpserver)) {
    Write-Warning "Report email not sent: set the from and smtpserver parameters"
}
if ($email -and $from -and $smtpserver){
    try {
        Send-MailMessage -To $email -From $from -Subject "VMware-Tools-Config-Update-Report-$Date" -Attachments "$ReportExport\VMware-Tools-Config-Update-Report-$Date.txt" -SmtpServer $smtpserver -Port 25 -WarningAction Ignore -ErrorAction Stop
    }
    catch {
        Write-Host "FAILED to send report email: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}
