param($vcenter,$username,$password,$vmname,$switch)
$ErrorActionPreference = 'Stop'
if ($vmname) { $vmname = @($vmname -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
if ($switch -notin @("on", "off")) { Write-Host "switch must be on or off, got: $switch" -ForegroundColor Red; exit 1 }
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null

$failed = 0
try {
    Connect-VIServer -Server $vcenter -User $username -Password $password -Force | Out-Null

    foreach ($name in $vmname) {
        try {
            $vm = Get-VM -Name $name
            if ($switch -eq "on") {
                if ($vm.PowerState -eq 'PoweredOn') { Write-Host "$name is already on"; continue }
                Write-Host "Turning on $name" -ForegroundColor Green
                Start-VM -VM $vm -Confirm:$false | Out-Null
            }
            else {
                if ($vm.PowerState -eq 'PoweredOff') { Write-Host "$name is already off"; continue }
                Write-Host "Shutting down guest OS on $name" -ForegroundColor Yellow
                Shutdown-VMGuest -VM $vm -Confirm:$false | Out-Null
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
