param (
    [Parameter(Mandatory = $true)]
    [string]$vcenter,
    # The CSV file to import (needs a Name column)
    [string]$FileList = "C:\Temp\vmtags.csv",
    # Tags to apply to every VM in the CSV
    [string[]]$Tags = @("Non-prod", "App")
)

Connect-VIServer -Server $vcenter -ErrorAction Stop | Out-Null

$VMList = Import-CSV $FileList
ForEach ($Line in $VMList)
{
    foreach ($tag in $Tags) {
        Get-Vm $Line.Name | New-TagAssignment -Tag $tag -Confirm:$false
    }
}

Disconnect-VIServer -Server $vcenter -Confirm:$false
