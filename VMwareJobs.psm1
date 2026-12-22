# Shared helpers for the Jenkins VMware jobs in this repo.
# Scripts load it with: Import-Module (Join-Path $PSScriptRoot 'VMwareJobs.psm1') -Force
# so it must sit in the same folder as the scripts.

function Import-PowerCLICore {
    # Works with VMware.PowerCLI 12/13 and VCF.PowerCLI 9.x
    Import-Module VMware.VimAutomation.Core -ErrorAction Stop
}

function ConvertTo-NameList {
    # Turns a Jenkins multi-line or comma-separated text parameter into a clean list:
    # handles Windows line endings, trims spaces and drops blank entries.
    param(
        [AllowNull()][AllowEmptyString()]
        [string]$Text,
        [switch]$Comma
    )
    if (-not $Text) { return @() }
    $pattern = if ($Comma) { ',' } else { '\r?\n' }
    return @($Text -split $pattern | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

function Invoke-VCenterJob {
    # Connects to one vCenter (or ESXi host), runs $Action once per item, and always disconnects.
    # A failure on one item is reported and the rest still run. Returns the number of failures,
    # counting a failed connection as one.
    param(
        [Parameter(Mandatory)][string]$Server,
        [string]$User,
        [string]$Password,
        [Parameter(Mandatory)][string[]]$Items,
        [Parameter(Mandatory)][scriptblock]$Action
    )
    $ErrorActionPreference = 'Stop'
    $failed = 0
    Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null
    try {
        Connect-VIServer -Server $Server -User $User -Password $Password -Force | Out-Null
        foreach ($item in $Items) {
            try {
                $null = & $Action $item
            }
            catch {
                Write-Host "FAILED on ${item}: $($_.Exception.Message)" -ForegroundColor Red
                $failed++
            }
        }
    }
    catch {
        Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red
        $failed++
    }
    finally {
        Disconnect-VIServer -Server $Server -Force -Confirm:$false -ErrorAction SilentlyContinue
    }
    if ($failed) { Write-Host "$failed item(s) failed" -ForegroundColor Red }
    return $failed
}

function Send-JobReport {
    # Emails a report file. Returns $false only when a send was attempted and failed,
    # so the caller can fail the job. Skips (with a warning) when mail settings are missing.
    param(
        [string]$To,
        [string]$From,
        [string]$SmtpServer,
        [Parameter(Mandatory)][string]$Subject,
        [Parameter(Mandatory)][string]$Attachment
    )
    if (-not $To) { return $true }
    if (-not ($From -and $SmtpServer)) {
        Write-Warning "Report email not sent: set the from and smtpserver parameters"
        return $true
    }
    try {
        Send-MailMessage -To $To -From $From -Subject $Subject -Attachments $Attachment -SmtpServer $SmtpServer -Port 25 -WarningAction Ignore -ErrorAction Stop
        return $true
    }
    catch {
        Write-Host "FAILED to send report email: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

Export-ModuleMember -Function Import-PowerCLICore, ConvertTo-NameList, Invoke-VCenterJob, Send-JobReport
