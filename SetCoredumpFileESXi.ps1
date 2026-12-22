# Sets a coredump file on the given datastore for every ESXi host in the vCenter.
param (
    [Parameter(Mandatory = $true)]
    [string]$vcenter,
    [Parameter(Mandatory = $true)]
    [string]$user,
    [Parameter(Mandatory = $true)]
    [string]$password,
    [Parameter(Mandatory = $true)]
    [string]$datastore
)

Connect-VIServer -Server $vcenter -User $user -Password $password -ErrorAction Stop | Out-Null

foreach ($hst in Get-VMHost) {
    Write-Host "Adding coredump file for $($hst.Name) on $datastore"
    $esxcli = Get-EsxCli -VMHost $hst -V2
    $esxcli.system.coredump.file.add.Invoke(@{
        datastore = $datastore
        enable    = $true
        file      = $hst.Name
    })
}

Disconnect-VIServer -Server $vcenter -Force -Confirm:$false -ErrorAction SilentlyContinue
