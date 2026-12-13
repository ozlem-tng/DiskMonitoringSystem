# Historical Disk Usage Analysis

param(
    [string]$diskName = "C"
)

# Report path
$reportPath = Join-Path $PSScriptRoot "reports\disk_usage.csv"

# Validate report file
if (-not (Test-Path -LiteralPath $reportPath -PathType Leaf)) {
    Write-Error "Report file not found."
    return
}

# Read and filter historical records
$history = @(
    Import-Csv -LiteralPath $reportPath |
        Where-Object { $_.Disk -eq $diskName } |
        Sort-Object Timestamp
)

# Validate record count
if ($history.Count -lt 2) {
    Write-Warning "At least two records are required."
    return
}

# Get latest records
$previous = $history[-2]
$current = $history[-1]

# Convert CSV values to numbers
$culture = [System.Globalization.CultureInfo]::GetCultureInfo("tr-TR")

$previousUsed = [double]::Parse($previous.UsedGB, $culture)
$currentUsed = [double]::Parse($current.UsedGB, $culture)

# Calculate usage difference
$difference = [Math]::Round(
    $currentUsed - $previousUsed, 2
)

# Display analysis
Write-Host "Historical Disk Usage Analysis"
Write-Host "------------------------------"

Write-Host "Disk: $diskName"
Write-Host "Previous date: $($previous.Timestamp)"
Write-Host "Current date: $($current.Timestamp)"
Write-Host "Previous usage: $previousUsed GB"
Write-Host "Current usage: $currentUsed GB"
Write-Host "Difference: $difference GB"

# Determine usage trend
if ($difference -gt 0) {
    Write-Host "Disk usage increased." -ForegroundColor Yellow
}
elseif ($difference -lt 0) {
    Write-Host "Disk usage decreased." -ForegroundColor Green
}
else {
    Write-Host "No change detected." -ForegroundColor Cyan
}

Write-Host "------------------------------"