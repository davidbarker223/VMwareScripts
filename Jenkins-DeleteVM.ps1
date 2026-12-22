# dryrun: set to true to only list what would be deleted
param($vcenter,$username,$password,$vmname,$dryrun)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force

$vmname = ConvertTo-NameList $vmname
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
$dryrun = ($dryrun -and "$dryrun" -ne 'false')
$failed = Invoke-VCenterJob -Server $vcenter -User $username -Password $password -Items $vmname -Action {
    param($name)
    $vm = Get-VM -Name $name
    if ($vm.PowerState -ne 'PoweredOff') { throw "VM is $($vm.PowerState). Power it off before deleting." }
    if ($dryrun) {
        Write-Host "DRY RUN: would delete VM $name" -ForegroundColor Yellow
    }
    else {
        Write-Host "Deleting VM $name" -ForegroundColor Green
        Remove-VM -VM $vm -DeletePermanently -Confirm:$false
    }
}

if ($failed) { exit 1 }
