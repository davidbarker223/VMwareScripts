param($VIserver,$username,$password,$VMhosts,$switch)
$ErrorActionPreference = 'Stop'
if ($VMhosts) { $VMhosts = @($VMhosts -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if (-not $VMhosts) { Write-Host "No host names given" -ForegroundColor Red; exit 1 }
if ($switch -notin @("on", "off")) { Write-Host "switch must be on or off, got: $switch" -ForegroundColor Red; exit 1 }
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null

$failed = 0
try {
    Connect-VIServer -Server $VIserver -User $username -Password $password -Force | Out-Null

    foreach ($name in $VMhosts) {
        try {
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
    Disconnect-VIServer -Server $VIserver -Force -Confirm:$false -ErrorAction SilentlyContinue
}

if ($failed) {
    Write-Host "$failed item(s) failed" -ForegroundColor Red
    exit 1
}
