param($vcenter,$username,$password,$vmname,$cluster)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force

$vmname = ConvertTo-NameList $vmname
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
$failed = Invoke-VCenterJob -Server $vcenter -User $username -Password $password -Items $vmname -Action {
    param($name)
    Write-Host "Moving VM $name to $cluster" -ForegroundColor Green
    Move-VM -VM (Get-VM -Name $name) -Destination (Get-Cluster -Name $cluster) -Confirm:$false | Out-Null
}

if ($failed) { exit 1 }
