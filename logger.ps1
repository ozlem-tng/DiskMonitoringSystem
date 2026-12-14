# Central Logging System

# Log Rotation

function Invoke-LogRotation {

    param(
        [string]$logPath,
        [long]$maxLogSize = 5MB
    )

    if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
        return
    }

    $logFile = Get-Item -LiteralPath $logPath -ErrorAction Stop

    if ($logFile.Length -ge $maxLogSize) {

        $timestamp = Get-Date -Format "yyyyMMdd_HHmmss_fff"

        $archiveName = "monitor_$timestamp.log"

        Rename-Item -LiteralPath $logPath `
            -NewName $archiveName `
            -ErrorAction Stop

        Write-Host "Log archived: $archiveName"
    }
}


# Log Retention

function Remove-OldLogs {

    param(
        [string]$logDirectory,

        [ValidateRange(1, 3650)]
        [int]$retentionDays = 30,

        [switch]$preview
    )

    if (-not (Test-Path -LiteralPath $logDirectory -PathType Container)) {
        return
    }

    $cutoffDate = (Get-Date).AddDays(-$retentionDays)

    $oldLogs = Get-ChildItem -LiteralPath $logDirectory `
        -File -Filter "monitor_*.log" -ErrorAction Stop |
    Where-Object {
        $_.Name -match '^monitor_\d{8}_\d{6}_\d{3}\.log$' -and
        $_.LastWriteTime -lt $cutoffDate -and
        -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
    }

    foreach ($log in $oldLogs) {

        Remove-Item -LiteralPath $log.FullName `
            -WhatIf:$preview `
            -ErrorAction Stop
    }
}

function Write-Log {

    param(
        [Parameter(Mandatory = $true)]
        [string]$message,

        [ValidateSet("INFO", "WARNING", "ERROR", "CRITICAL")]
        [string]$level = "INFO"
    )

    try {
        # Log configuration
        $logDirectory = Join-Path $PSScriptRoot "logs"
        $logPath = Join-Path $logDirectory "monitor.log"

        # Create log directory
        if (-not (Test-Path -LiteralPath $logDirectory -PathType Container)) {
            New-Item -ItemType Directory -Path $logDirectory `
                -ErrorAction Stop | Out-Null
        }

        # Check log file size
        Invoke-LogRotation -logPath $logPath -maxLogSize 5MB

        # Create log entry
        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $logEntry = "[$timestamp] [$level] $message"

        # Save log entry
        Add-Content -LiteralPath $logPath `
            -Value $logEntry `
            -Encoding UTF8 `
            -ErrorAction Stop
    }
    catch {
        # Fallback mechanism
        Write-Warning "Unable to write log: $($_.Exception.Message)"
        Write-Warning "Original log: [$level] $message"
    }
}