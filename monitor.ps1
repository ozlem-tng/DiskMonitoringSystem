# Load logging functions

. (Join-Path $PSScriptRoot "logger.ps1")

$startTime = Get-Date

try {

    Write-Log -message "Disk monitoring started."
    
    # Disk Monitoring System

    Write-Host "Disk Monitoring System"
    Write-Host "----------------------"

    # Warning thresholds
    $warningThreshold = 80
    $criticalThreshold = 90

    # Report configuration
    $reportDirectory = Join-Path $PSScriptRoot "reports"
    $reportPath = Join-Path $reportDirectory "disk_usage.csv"

    # Create report directory if it does not exist
    if (-not (Test-Path -LiteralPath $reportDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $reportDirectory -ErrorAction Stop |
        Out-Null
    }

    # Get disk information
    $disks = Get-PSDrive -PSProvider FileSystem -ErrorAction Stop
    foreach ($disk in $disks) {

        # Calculate total capacity
        $total = $disk.Used + $disk.Free

        if ($total -le 0) {
            continue
        }

        # Convert bytes to GB
        $usedGB = [Math]::Round($disk.Used / 1GB, 2)
        $freeGB = [Math]::Round($disk.Free / 1GB, 2)
        $totalGB = [Math]::Round($total / 1GB, 2)

        # Calculate usage percentage
        $usagePercent = ($disk.Used / $total) * 100

        # Determine disk status
        if ($usagePercent -ge $criticalThreshold) {
            $status = "CRITICAL"
            $color = "Red"
        }
        elseif ($usagePercent -ge $warningThreshold) {
            $status = "WARNING"
            $color = "Yellow"
        }
        else {
            $status = "NORMAL"
            $color = "Green"
        }

        # Log disk status
        $logLevel = switch ($status) {
            "CRITICAL" { "CRITICAL" }
            "WARNING" { "WARNING" }
            default { "INFO" }
        }

        Write-Log -level $logLevel `
            -message "Disk $($disk.Name): Usage $([Math]::Round($usagePercent, 2))%, Status: $status"

        # Create report record
        $record = [PSCustomObject]@{
            Timestamp    = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            Disk         = $disk.Name
            TotalGB      = $totalGB
            UsedGB       = $usedGB
            FreeGB       = $freeGB
            UsagePercent = [Math]::Round($usagePercent, 2)
            Status       = $status
        }
        # Save record to CSV
        $record | Export-Csv -LiteralPath $reportPath `
            -Append -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
  

        # Display disk information
        Write-Host "Disk: $($disk.Name)"
        Write-Host "Total Capacity: $totalGB GB"
        Write-Host "Used Space: $usedGB GB"
        Write-Host "Free Space: $freeGB GB"
        Write-Host "Usage: $([Math]::Round($usagePercent, 2)) %"

        Write-Host "Status: $status" -ForegroundColor $color

        Write-Host "----------------------"
    }
    Write-Host "Report saved to: $reportPath" -ForegroundColor Cyan

    Write-Log -message "Disk monitoring completed successfully."
}
catch {

    $errorMessage = $_.Exception.Message

    Write-Log -level ERROR `
        -message "Disk monitoring failed: $errorMessage"

    throw
}
finally {

    $endTime = Get-Date
    $duration = $endTime - $startTime

    $seconds = [Math]::Round($duration.TotalSeconds, 2)

    Write-Log -message "Execution finished. Duration: $seconds seconds."

    Write-Host "Execution duration: $seconds seconds"
}