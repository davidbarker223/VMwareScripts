param($vcenters, $username, $password)

$vcenters = $vcenters.Split(',')

#Set-PowerCLIConfiguration -Scope AllUsers -InvalidCertificateAction Ignore -Confirm:$false
#Set-PowerCLIConfiguration -Scope AllUsers -ParticipateInCEIP $false -Confirm:$false

#Works with VMware.PowerCLI 12/13 and VCF.PowerCLI 9.x
Import-Module VMware.VimAutomation.Core -ErrorAction Stop


$VIRoleFilePath = "D:\jenkinshome\Scripts\roles"

$RoleFiles = Get-ChildItem -Path $VIRoleFilePath -Filter *.role


foreach ($vcenter in $vcenters) {
    write-host '****************************************' -ForegroundColor Cyan
    write-host
    write-host "Connecting to $vcenter vCenter" -foregroundcolor Green

    Connect-VIServer -Server $vcenter -user $username -password $password -WarningAction SilentlyContinue

    :Role foreach ($Role in $RoleFiles) {

        $VIRoleFullName = $Role.FullName
        $VIRoleName = $Role.BaseName
        [string[]]$VIRoleFileContent = Get-Content $VIRoleFullName -ErrorAction SilentlyContinue
            
        $VIRole = Get-VIRole -Name $VIRoleName -ErrorAction SilentlyContinue

            if (-not $VIRole) {
                Write-Host "Role $VIRoleName Not Found in $($vcenter), progressing..." -ForegroundColor Yellow
                Write-Host "Importing Role $VIRoleName in $($vcenter)..." -ForegroundColor Green
                New-VIRole -Name $VIRoleName -Privilege (Get-VIPrivilege -Id $VIRoleFileContent -ErrorAction SilentlyContinue)
                Continue Role
                
            }
            # Only change what differs, adding before removing, so nobody loses access mid-update.
            # System.* privileges are on every role and can't be removed, so they are left alone.
            $RoleDiff = @(Compare-Object $VIRole.PrivilegeList $VIRoleFileContent)
            $ToAdd = @($RoleDiff | Where-Object SideIndicator -eq '=>' | ForEach-Object InputObject)
            $ToRemove = @($RoleDiff | Where-Object SideIndicator -eq '<=' | ForEach-Object InputObject | Where-Object { $_ -notlike 'System.*' })
            if ($ToAdd -or $ToRemove) {
                Write-Host "Role $($VIRole.Name) changed in $($vcenter), updating..." -ForegroundColor Green
                if ($ToAdd) {
                    Write-Host "  Adding: $($ToAdd -join ', ')"
                    Set-VIRole -Role $VIRole -AddPrivilege (Get-VIPrivilege -Id $ToAdd) | Out-Null
                }
                if ($ToRemove) {
                    Write-Host "  Removing: $($ToRemove -join ', ')"
                    Set-VIRole -Role $VIRole -RemovePrivilege (Get-VIPrivilege -Id $ToRemove) | Out-Null
                }
            }
            else {
                Write-Host "Role $($VIRole.Name) unchanged in $($vcenter), skipping..." -ForegroundColor Green
                Continue Role
            }

    }

    Start-Sleep 5

    Disconnect-viserver -Server $vcenter -Force -Confirm:$false

}
