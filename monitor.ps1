# Disk Monitoring System

Write-Host "Disk Monitoring System"
Write-Host "----------------------"

# Warning thresholds
$warningThreshold = 80
$criticalThreshold = 90

# Get disk information
$disks = Get-PSDrive -PSProvider FileSystem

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

    # Display disk information
    Write-Host "Disk: $($disk.Name)"
    Write-Host "Total Capacity: $totalGB GB"
    Write-Host "Used Space: $usedGB GB"
    Write-Host "Free Space: $freeGB GB"
    Write-Host "Usage: $([Math]::Round($usagePercent, 2)) %"

    Write-Host "Status: $status" -ForegroundColor $color

    Write-Host "----------------------"
}