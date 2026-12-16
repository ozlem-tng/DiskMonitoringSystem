
# Disk Monitoring System - Scheduler Installation

param(
    [string]$path = [Environment]::GetFolderPath('Desktop'),

    [string]$diskName = "C",

    [ValidateRange(1, 24)]
    [int]$intervalHours = 1,

    [ValidateRange(1, 10000)]
    [int]$top = 10
)

$ErrorActionPreference = "Stop"

$taskName = "DiskMonitoringSystem"

$scriptPath = Join-Path $PSScriptRoot "run-monitoring.ps1"

if (-not (Test-Path -LiteralPath $scriptPath -PathType Leaf)) {
    throw "Monitoring script not found."
}

if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    throw "Directory not found: $path"
}

$path = (Resolve-Path -LiteralPath $path).Path

if (Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue) {
    Write-Warning "Scheduled task already exists."
    return
}

# Configure PowerShell action
$powerShellPath = Join-Path $PSHOME "powershell.exe"

$arguments = "-NoProfile -NonInteractive -File `"$scriptPath`" -path `"$path`" -diskName `"$diskName`" -top $top"

$action = New-ScheduledTaskAction `
    -Execute $powerShellPath `
    -Argument $arguments `
    -WorkingDirectory $PSScriptRoot

# Configure hourly trigger
$trigger = New-ScheduledTaskTrigger `
    -Once `
    -At (Get-Date).AddMinutes(1) `
    -RepetitionInterval (New-TimeSpan -Hours $intervalHours)

# Configure task settings
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -MultipleInstances IgnoreNew `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 30)

# Configure current user
$currentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name

$principal = New-ScheduledTaskPrincipal `
    -UserId $currentUser `
    -LogonType Interactive `
    -RunLevel Limited

# Register scheduled task
Register-ScheduledTask `
    -TaskName $taskName `
    -Action $action `
    -Trigger $trigger `
    -Settings $settings `
    -Principal $principal `
    -Description "Automated disk monitoring and folder growth analysis" |
    Out-Null

Write-Host "Scheduled task installed successfully." -ForegroundColor Green
Write-Host "Task name: $taskName"
Write-Host "Scan path: $path"
Write-Host "Interval: $intervalHours hour(s)"
