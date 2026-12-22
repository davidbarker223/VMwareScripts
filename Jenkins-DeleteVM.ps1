# dryrun: set to true to only list what would be deleted
param($vcenter,$username,$password,$vmname,$dryrun)
$ErrorActionPreference = 'Stop'
if ($vmname) { $vmname = @($vmname -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
$dryrun = ($dryrun -and "$dryrun" -ne 'false')
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null

$failed = 0
try {
    Connect-VIServer -Server $vcenter -User $username -Password $password -Force | Out-Null

    foreach ($name in $vmname) {
        try {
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
        catch {
            Write-Host "FAILED on ${name}: $($_.Exception.Message)" -ForegroundColor Red
            $failed++
        }
    }
}
catch {
    Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red
    $failed++
}
finally {
    Disconnect-VIServer -Server $vcenter -Force -Confirm:$false -ErrorAction SilentlyContinue
}

if ($failed) {
    Write-Host "$failed item(s) failed" -ForegroundColor Red
    exit 1
}
