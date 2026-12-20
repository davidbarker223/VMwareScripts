# Exports the VMs that have a tag in the Backups category whose name starts with "Backup".
param (
    [Parameter(Mandatory = $true)]
    [string]$vcenter,
    [string]$OutputPath = "C:\temp\tagged.csv"
)

Connect-VIServer -Server $vcenter -ErrorAction Stop | Out-Null

Get-VM | Get-TagAssignment |
    Where-Object { $_.Tag.Category.Name -eq 'Backups' -and $_.Tag.Name -like 'Backup*' } |
    Select-Object @{N = 'VM'; E = { $_.Entity.Name } } |
    Export-Csv -Path $OutputPath -NoTypeInformation

Disconnect-VIServer -Server $vcenter -Confirm:$false
