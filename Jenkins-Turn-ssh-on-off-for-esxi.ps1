param($VIserver,$username,$password,$VMhosts,$switch)
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force

$VMhosts = ConvertTo-NameList $VMhosts
if (-not $VMhosts) { Write-Host "No host names given" -ForegroundColor Red; exit 1 }
if ($switch -notin @("on", "off")) { Write-Host "switch must be on or off, got: $switch" -ForegroundColor Red; exit 1 }
$failed = Invoke-VCenterJob -Server $VIserver -User $username -Password $password -Items $VMhosts -Action {
    param($name)
    $ssh = Get-VMHostService -VMHost $name | Where-Object { $_.Key -eq "TSM-SSH" }
    if ($switch -eq "on") {
        Write-Host "Enabling SSH on $name" -ForegroundColor Green
        $ssh | Set-VMHostService -Policy "on" -Confirm:$false | Out-Null
        $ssh | Start-VMHostService -Confirm:$false | Out-Null
    }
    else {
        Write-Host "Disabling SSH on $name" -ForegroundColor Yellow
        $ssh | Stop-VMHostService -Confirm:$false | Out-Null
        $ssh | Set-VMHostService -Policy "off" -Confirm:$false | Out-Null
    }
}

if ($failed) { exit 1 }
