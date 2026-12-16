# Central Monitoring Orchestrator

param(
    [string]$path = [Environment]::GetFolderPath('Desktop'),

    [string]$diskName = "C",

    [ValidateRange(1, 10000)]
    [int]$top = 10
)

# Load logging functions
. (Join-Path $PSScriptRoot "logger.ps1")

# Start execution timer
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()


$mutex = [System.Threading.Mutex]::new(
    $false,
    "Global\DiskMonitoringSystem"
)

$lockAcquired = $false


function Invoke-MonitoringStep {
    param(
        [string]$name,
        [scriptblock]$action
    )

    $ErrorActionPreference = "Stop"

    Write-Host "`nRunning: $name" -ForegroundColor Cyan
    Write-Log -message "Step started: $name"

    try {
        & $action

        Write-Log -message "Step completed: $name"
    }
    catch {
        Write-Log -level ERROR `
            -message "Step failed: $name - $($_.Exception.Message)"

        throw
    }
}

try {
    try {
        $lockAcquired = $mutex.WaitOne(0)
    }
    catch [System.Threading.AbandonedMutexException] {
        $lockAcquired = $true
    }

    if (-not $lockAcquired) {
        Write-Warning "Monitoring is already running."
        return
    }

    Write-Log -message "Central monitoring started."

    Invoke-MonitoringStep -name "Disk Monitoring" -action {

        & (Join-Path $PSScriptRoot "monitor.ps1")
    }

    # Folder size analysis
    Invoke-MonitoringStep -name "Folder Analysis" -action {

        & (Join-Path $PSScriptRoot "folder-analysis.ps1") `
            -path $path -top $top
    }

    # Historical disk analysis
    Invoke-MonitoringStep -name "Historical Disk Analysis" -action {

        & (Join-Path $PSScriptRoot "history-analysis.ps1") `
            -diskName $diskName
    }

    # Folder growth analysis
    Invoke-MonitoringStep -name "Folder Growth Analysis" -action {

        & (Join-Path $PSScriptRoot "folder-growth-analysis.ps1") `
            -path $path -top $top
    }

    # Log retention preview
    Invoke-MonitoringStep -name "Log Retention" -action {

        Remove-OldLogs `
            -logDirectory (Join-Path $PSScriptRoot "logs") `
            -retentionDays 30 `
            -preview
    }

    # CSV report retention
    Invoke-MonitoringStep -name "Report Retention" -action {

        & (Join-Path $PSScriptRoot "report-retention.ps1") `
            -retentionDays 30 -preview
    }

    Write-Log -message "Central monitoring completed successfully."
}
catch {

    Write-Log -level ERROR `
        -message "Central monitoring failed: $($_.Exception.Message)"

    throw
}
finally {
    try {
        if ($lockAcquired) {

            $stopwatch.Stop()

            $seconds = [Math]::Round(
                $stopwatch.Elapsed.TotalSeconds, 2
            )

            Write-Log -message "Total execution duration: $seconds seconds."

            Write-Host "`nTotal execution duration: $seconds seconds"
        }
    }
    finally {
        if ($lockAcquired) {
            $mutex.ReleaseMutex()
        }

        $mutex.Dispose()
    }
}