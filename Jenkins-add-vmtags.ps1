param($vcenter,$username,$password,$vmname,$envtag,$apptag,$exctag,$backtag)
$ErrorActionPreference = 'Stop'
if ($vmname) { $vmname = @($vmname -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
if (-not $vmname) { Write-Host "No VM names given" -ForegroundColor Red; exit 1 }
$tags = @($envtag, $apptag, $exctag, $backtag) | Where-Object { $_ }
Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null

$failed = 0
try {
    Connect-VIServer -Server $vcenter -User $username -Password $password -Force | Out-Null

    foreach ($name in $vmname) {
        try {
            Write-Host "Adding tags on $name" -ForegroundColor Green
            $vm = Get-VM -Name $name
            foreach ($tag in $tags) { $vm | New-TagAssignment -Tag $tag -Confirm:$false | Out-Null }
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
