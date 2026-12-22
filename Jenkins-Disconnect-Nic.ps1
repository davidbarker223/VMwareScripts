param($vcenter,$username,$password,$vmname,$screamtag)
$ErrorActionPreference = 'Stop'
if ($vmname) { $vmname = @($vmname -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null

$failed = 0
try {
    Connect-VIServer -Server $vcenter -User $username -Password $password -Force | Out-Null

    foreach ($name in $vmname) {
        try {
            Write-Host "Disabling NIC and adding tag to $name" -ForegroundColor Green
            $vm = Get-VM -Name $name
            $vm | Get-NetworkAdapter | Where-Object { $_.ConnectionState.Connected } | Set-NetworkAdapter -Connected:$false -StartConnected:$false -Confirm:$false | Out-Null
            $vm | New-TagAssignment -Tag $screamtag -Confirm:$false | Out-Null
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
