# VMwareScripts

PowerCLI scripts for managing vSphere. Most run as Jenkins jobs; a few are run by hand.

## Requirements

- PowerShell 5.1 or 7.x
- VMware PowerCLI 12/13 or VCF.PowerCLI 9.x (`VMware.VimAutomation.Core`)
- For the Jenkins jobs: `VMwareJobs.psm1` must be in the same folder as the scripts. They load it from there.

## Jenkins jobs

Every job takes `username` and `password` after the vCenter. Parameters are listed in order, because jobs may pass them by position. Multi-line VM or host lists take one name per line; `vcenters` is comma-separated.

The action jobs process every name in the list. If any name fails, or the connection fails, the job exits 1 and shows as failed in Jenkins.

| Script | What it does | Parameters after vCenter, username, password |
|---|---|---|
| Jenkins-DeleteVM.ps1 | Permanently deletes powered-off VMs | `vmname` (multi-line), `dryrun` (optional, `true` = list only) |
| Jenkins-DeleteSnapshot.ps1 | Deletes all snapshots on the given VMs | `vmname` (multi-line) |
| Jenkins-Disconnect-Nic.ps1 | Disconnects VM NICs and adds a tag ("scream test") | `vmname`, `screamtag` |
| Jenkins-Move-VM-Cluster.ps1 | Moves VMs to another cluster | `vmname`, `cluster` |
| Jenkins-Turn-power-on-off-virtualmachines.ps1 | Powers VMs on, or shuts down their guest OS | `vmname`, `switch` (`on`/`off`) |
| Jenkins-Turn-ssh-on-off-for-esxi.ps1 | Enables or disables SSH on ESXi hosts | `VMhosts` (multi-line), `switch` (`on`/`off`) |
| Jenkins-add-vmtags.ps1 | Adds tags to VMs (empty tags are skipped) | `vmname`, `envtag`, `apptag`, `exctag`, `backtag` |
| Jenkins-Import-vCenter-Roles-v3.0.ps1 | Creates or updates roles from `*.role` files in `D:\jenkinshome\Scripts\roles` | none (`vcenters` is comma-separated) |
| Jenkins-VM-HW-VMware-Update-VM-HW.ps1 | Schedules a VM hardware upgrade on Windows VMs from a CSV and reboots those with VMware Tools | `email`, `vmx_version`, `file`, `from`, `smtpserver` |
| Jenkins-VM-Network-Connection-Config.ps1 | Sets NIC "connected" / "connect at power on" for VMs in a CSV | `file`, `VM_NIC_Connect_at_Power_On`, `VM_NIC_Connected` |
| Jenkins-VM-Power-Status-Check.ps1 | Reports power state of VMs in a CSV | `file`, `email`, `from`, `smtpserver` |
| Jenkins-VM-Tools-VMware-Update-Tools-Policy.ps1 | Sets Tools upgrade policy to UpgradeAtPowerCycle on Windows VMs | `email`, `from`, `smtpserver` |
| Jenkins-VM-Tools-Set-All-Manual-VMware-Update-Tools-Policy.ps1 | Sets Tools upgrade policy to manual on all VMs | `email`, `from`, `smtpserver` |
| Jenkins-VM-Tools-VMware-Check-for-Tools-Mounted.ps1 | Reports VMs with the Tools ISO mounted | `email`, `from`, `smtpserver` |
| Jenkins-VM-Tools-VMware-Check-Host-Tools-Files.ps1 | Reports each host's ProductLocker location | `email`, `from`, `smtpserver` |

CSV files need `Name` and `vc` columns. Reports are written to `$env:WORKSPACE`. They're emailed only when `email`, `from` and `smtpserver` are all set, and a failed send fails the job.

## Scripts run by hand

Run these after `Connect-VIServer` or pass `-vcenter`, depending on the script.

| Script | What it does |
|---|---|
| CreateTagCategory.ps1 | Creates the `Exception` tag category and its Snapshot/Idle/PoweredOff tags |
| DeleteSnapshots.ps1 | Deletes snapshots older than `-Days` (default 3), skipping VMs tagged `Exception/Snapshot` |
| CustomAttributeExport.ps1 / CustomAttributeImport.ps1 | Exports or imports VM custom attributes as CSV |
| applytagtovm.ps1 | Applies `-Tags` to every VM listed in a CSV |
| gettags.ps1 | Exports VMs with a `Backups/Backup*` tag to CSV |
| SetCoredumpFileESXi.ps1 | Adds a coredump file on `-datastore` for every host |
| createvMotionNIC.ps1 | Creates two vMotion VMkernel adapters on a host |

## Checks

Each push and pull request runs a GitHub Action that parses every script and runs PSScriptAnalyzer with `PSScriptAnalyzerSettings.psd1`. To run the same checks locally:

```powershell
Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1
```
