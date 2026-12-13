# Disk Monitoring System

Write-Host "Disk Monitoring System"
Write-Host "----------------------"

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
    $usagePercent = [Math]::Round(
        ($disk.Used / $total) * 100, 2
    )

    # Display disk information
    Write-Host "Disk: $($disk.Name)"
    Write-Host "Total Capacity: $totalGB GB"
    Write-Host "Used Space: $usedGB GB"
    Write-Host "Free Space: $freeGB GB"
    Write-Host "Usage: $usagePercent %"
    Write-Host "----------------------"
}