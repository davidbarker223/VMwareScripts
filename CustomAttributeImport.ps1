param (
    [Parameter(Mandatory = $true)]
    [string]$vcenter,
    # The CSV file to import
    [string]$FileList = "C:\Temp\import.csv"
)

Connect-VIServer -Server $vcenter -ErrorAction Stop | Out-Null

$VMList = Import-CSV $FileList
ForEach ($Line in $VMList)
{
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Business Unit" -Value $Line."Business Unit"
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Core Application" -Value $Line."Core Application"
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Data Classification" -Value $Line."Data Classification"
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Environment" -Value $Line.Environment
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "IT Owner" -Value $Line."IT Owner"
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Intermapper Map" -Value $Line."Intermapper Map"
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Patch Group" -Value $Line."Patch Group"
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Product Owner" -Value $Line."Product Owner"
    Get-Vm $Line.VMName | Set-Annotation -CustomAttribute "Server Role" -Value $Line."Server Role"
}

Disconnect-VIServer -Server $vcenter -Confirm:$false
