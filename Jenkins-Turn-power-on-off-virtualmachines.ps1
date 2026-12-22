param($vcenter,$username,$password,$vmname,$switch)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force

$vmname = ConvertTo-NameList $vmname
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
if ($switch -notin @("on", "off")) { Write-Host "switch must be on or off, got: $switch" -ForegroundColor Red; exit 1 }
$failed = Invoke-VCenterJob -Server $vcenter -User $username -Password $password -Items $vmname -Action {
    param($name)
    $vm = Get-VM -Name $name
    if ($switch -eq "on") {
        if ($vm.PowerState -eq 'PoweredOn') { Write-Host "$name is already on"; return }
        Write-Host "Turning on $name" -ForegroundColor Green
        Start-VM -VM $vm -Confirm:$false | Out-Null
    }
    else {
        if ($vm.PowerState -eq 'PoweredOff') { Write-Host "$name is already off"; return }
        Write-Host "Shutting down guest OS on $name" -ForegroundColor Yellow
        Shutdown-VMGuest -VM $vm -Confirm:$false | Out-Null
    }
}

if ($failed) { exit 1 }
