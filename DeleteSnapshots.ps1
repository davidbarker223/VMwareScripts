# Deletes snapshots older than $Days on every VM, except VMs tagged Exception/Snapshot.
# Run after Connect-VIServer.
param (
    [int]$Days = 3,
    [string]$ExceptionCategory = "Exception",
    [string]$ExceptionTag = "Snapshot"
)

$excludedIds = @(Get-TagAssignment -Category $ExceptionCategory -ErrorAction SilentlyContinue |
    Where-Object { $_.Tag.Name -eq $ExceptionTag } |
    ForEach-Object { $_.Entity.Id })

$oldSnapshots = @(Get-VM |
    Where-Object { $excludedIds -notcontains $_.Id } |
    Get-Snapshot |
    Where-Object { $_.Created -lt (Get-Date).AddDays(-$Days) })

Write-Host "Skipping $($excludedIds.Count) VM(s) tagged $ExceptionCategory/$ExceptionTag"
$oldSnapshots | Select-Object VM, Name, Created | Format-Table -AutoSize

if ($oldSnapshots) {
    $oldSnapshots | Remove-Snapshot -Confirm:$false
}
