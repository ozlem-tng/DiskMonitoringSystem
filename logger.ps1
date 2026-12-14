# Central Logging System

function Write-Log {

    param(
        [Parameter(Mandatory = $true)]
        [string]$message,

        [ValidateSet("INFO", "WARNING", "ERROR", "CRITICAL")]
        [string]$level = "INFO"
    )

    # Log configuration
    $logDirectory = Join-Path $PSScriptRoot "logs"
    $logPath = Join-Path $logDirectory "monitor.log"

    # Create log directory
    if (-not (Test-Path -LiteralPath $logDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $logDirectory `
            -ErrorAction Stop | Out-Null
    }

    # Create log entry
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$level] $message"

    # Save log entry
    Add-Content -LiteralPath $logPath -Value $logEntry `
        -Encoding UTF8 -ErrorAction Stop
}