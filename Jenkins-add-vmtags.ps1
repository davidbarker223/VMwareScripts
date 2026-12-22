param($vcenter,$username,$password,$vmname,$envtag,$apptag,$exctag,$backtag)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force

$vmname = ConvertTo-NameList $vmname
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
$tags = @($envtag, $apptag, $exctag, $backtag) | Where-Object { $_ }
$failed = Invoke-VCenterJob -Server $vcenter -User $username -Password $password -Items $vmname -Action {
    param($name)
    Write-Host "Adding tags on $name" -ForegroundColor Green
    $vm = Get-VM -Name $name
    foreach ($tag in $tags) { $vm | New-TagAssignment -Tag $tag -Confirm:$false | Out-Null }
}

if ($failed) { exit 1 }
