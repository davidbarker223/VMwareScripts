param (
    [Parameter(Mandatory = $true)]
    [string]$vcenter,
    # Where the csv file is saved
    [string]$OutputPath = "C:\Temp\attributeexport.csv"
)

Connect-VIServer -Server $vcenter -ErrorAction Stop | Out-Null

Get-VM | ForEach-Object {
    $Summary = [ordered]@{ VMName = $_.Name }
    $_ | Get-Annotation | ForEach-Object { $Summary[$_.Name] = $_.Value }
    [pscustomobject]$Summary
} | Export-Csv -Path $OutputPath -NoTypeInformation

Disconnect-VIServer -Server $vcenter -Confirm:$false
