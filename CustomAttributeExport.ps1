param (
    [Parameter(Mandatory = $true)]
    [string]$vcenter,
    # Where the csv file is saved
    [string]$OutputPath = "C:\Temp\attributeexport.csv"
)

Connect-VIServer -Server $vcenter -ErrorAction Stop | Out-Null

$Report = @()

Get-VM | foreach {

    $Summary = "" | Select VMName

    $Summary.VMName = $_.Name

    $_ | Get-Annotation | foreach {

        Add-Member -InputObject $Summary -MemberType NoteProperty -Name $_.Name -Value $_.Value

    }

    $Report += $Summary

}

$Report | Export-Csv -Path $OutputPath -NoTypeInformation

Disconnect-VIServer -Server $vcenter -Confirm:$false
