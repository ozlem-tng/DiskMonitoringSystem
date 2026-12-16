
# Disk Monitoring System - Scheduler Removal

$ErrorActionPreference = "Stop"

$taskName = "DiskMonitoringSystem"

$task = Get-ScheduledTask `
    -TaskName $taskName `
    -ErrorAction SilentlyContinue

if (-not $task) {
    Write-Warning "Scheduled task not found."
    return
}

if ($task.State -eq "Running") {
    throw "Monitoring is running. Wait until it finishes."
}

Unregister-ScheduledTask `
    -TaskName $taskName `
    -Confirm

Write-Host "Scheduled task removal command completed."
