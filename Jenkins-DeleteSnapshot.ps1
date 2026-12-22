param($vcenter,$username,$password,$vmname)
$ErrorActionPreference = 'Stop'
if ($vmname) { $vmname = @($vmname -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null

$failed = 0
try {
    Connect-VIServer -Server $vcenter -User $username -Password $password -Force | Out-Null

    foreach ($name in $vmname) {
        try {
            $snapshots = @(Get-VM -Name $name | Get-Snapshot)
            Write-Host "Deleting $($snapshots.Count) snapshot(s) from VM $name" -ForegroundColor Green
            if ($snapshots) { $snapshots | Remove-Snapshot -Confirm:$false }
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
