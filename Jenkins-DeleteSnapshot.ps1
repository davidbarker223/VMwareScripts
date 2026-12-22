param($vcenter,$username,$password,$vmname)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force

$vmname = ConvertTo-NameList $vmname
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
$failed = Invoke-VCenterJob -Server $vcenter -User $username -Password $password -Items $vmname -Action {
    param($name)
    $snapshots = @(Get-VM -Name $name | Get-Snapshot)
    Write-Host "Deleting $($snapshots.Count) snapshot(s) from VM $name" -ForegroundColor Green
    if ($snapshots) { $snapshots | Remove-Snapshot -Confirm:$false }
}

if ($failed) { exit 1 }
