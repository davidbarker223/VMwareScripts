# Creates two vMotion VMkernel adapters on vSwitch0 of one host.
# Run after Connect-VIServer.
param (
    [Parameter(Mandatory = $true)]
    [string]$HostName,
    [Parameter(Mandatory = $true)]
    [string]$IP1,
    [Parameter(Mandatory = $true)]
    [string]$IP2,
    [Parameter(Mandatory = $true)]
    [string]$SubnetMask
)

$vmhost = Get-VMHost -Name $HostName
New-VMHostNetworkAdapter -VMHost $vmhost -PortGroup vmotion1 -VirtualSwitch vSwitch0 -IP $IP1 -SubnetMask $SubnetMask -VMotionEnabled $true
New-VMHostNetworkAdapter -VMHost $vmhost -PortGroup vmotion2 -VirtualSwitch vSwitch0 -IP $IP2 -SubnetMask $SubnetMask -VMotionEnabled $true
