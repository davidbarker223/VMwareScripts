param($vcenter,$username,$password,$vmname,$screamtag)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force

$vmname = ConvertTo-NameList $vmname
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
$failed = Invoke-VCenterJob -Server $vcenter -User $username -Password $password -Items $vmname -Action {
    param($name)
    Write-Host "Disabling NIC and adding tag to $name" -ForegroundColor Green
    $vm = Get-VM -Name $name
    $vm | Get-NetworkAdapter | Where-Object { $_.ConnectionState.Connected } | Set-NetworkAdapter -Connected:$false -StartConnected:$false -Confirm:$false | Out-Null
    $vm | New-TagAssignment -Tag $screamtag -Confirm:$false | Out-Null
}

if ($failed) { exit 1 }
