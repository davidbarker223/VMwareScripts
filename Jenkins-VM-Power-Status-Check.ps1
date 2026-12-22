param($vcenters, $username, $password, $file, $email, $from, $smtpserver)

$Date=(Get-Date -Format yyyy-MM-dd_HH-mm)

$ReportExport = "$env:WORKSPACE\VMware-VM-Power-Status-Check-Report"

Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force
Import-PowerCLICore

$VCSServers = ConvertTo-NameList $vcenters -Comma

$TargetVMList = $file
$TargetVMs = Import-Csv $TargetVMList

Start-Transcript -path "$ReportExport\VMware-VM-Power-Status-Check-Report-$Date.txt" -append


foreach ($VCSServer in $VCSServers) {
    write-host '****************************************' -ForegroundColor Cyan
    write-host
    write-host "Connecting to $VCSServer vCenter" -foregroundcolor Green

    connect-viserver $VCSServer -user $username -password $password -WarningAction SilentlyContinue

    Start-Sleep 2

    $TargetVMs_VC = $TargetVMs | Where-Object {$_.vc -match "$VCSServer"}

    write-host "Collecting Power State Info on VMs in vCenter $VCSServer...." -foregroundcolor Yellow
    $PreTargetVMCheck = foreach($TargetVM in $TargetVMs_VC) {

        $TargetVM = $TargetVM.Name

        $TargetVM_Check = $null
        $TargetVM_Check = Get-VM -Name $TargetVM -ErrorAction SilentlyContinue 
        $TargetVM_Check = $TargetVM_Check.Name

        
        if ($TargetVM -eq $TargetVM_Check) {
        Get-VM -Name $TargetVM | Select-Object Name,PowerState
        }

    }

    write-host "Power State Collection Complete on VMs in vCenter $VCSServer" -foregroundcolor Green
    Write-Output $PreTargetVMCheck | Sort-Object PowerState -Descending | Format-Table

    Start-Sleep 2

    Disconnect-viserver -Server $VCSServer -Force -Confirm:$false

    write-host '****************************************' -ForegroundColor Green
    write-host
}

Stop-Transcript

if (-not (Send-JobReport -To $email -From $from -SmtpServer $smtpserver -Subject "VMware-VM-Power-Status-Check-Report-$Date" -Attachment "$ReportExport\VMware-VM-Power-Status-Check-Report-$Date.txt")) {
    exit 1
}
