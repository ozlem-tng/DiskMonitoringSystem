# Folder Size Analysis

param(
    [string]$path = [Environment]::GetFolderPath('Desktop'),
    [int]$top = 10
)
if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    throw "Directory not found: $path"
}

# Report configuration
$reportDirectory = Join-Path $PSScriptRoot "reports"
$reportPath = Join-Path $reportDirectory "folder_usage.csv"

$scanReportPath = Join-Path $reportDirectory "folder_scans.csv"

if (-not (Test-Path -LiteralPath $reportDirectory -PathType Container)) {
    New-Item -ItemType Directory -Path $reportDirectory -ErrorAction Stop |
    Out-Null
}

# Snapshot information
$scanId = [Guid]::NewGuid().ToString()
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$scanPath = (Resolve-Path -LiteralPath $path -ErrorAction Stop).Path

$startTime = Get-Date

$folders = Get-ChildItem -LiteralPath $path `
    -Directory -ErrorAction Stop

$results = @(foreach ($folder in $folders) {
        # Skip directory links
        if ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            continue
        }

        # Reset scan errors
        $scanErrors = @()

        # Calculate folder size
        $measurement = Get-ChildItem -LiteralPath $folder.FullName `
            -Recurse -File -Force `
            -ErrorAction SilentlyContinue `
            -ErrorVariable +scanErrors |
        Measure-Object -Property Length -Sum


        [PSCustomObject]@{
            ScanId     = $scanId
            Timestamp  = $timestamp
            ScanPath   = $scanPath
            Name       = $folder.Name
            Path       = $folder.FullName
            SizeBytes  = [long]$measurement.Sum
            SizeGB     = [Math]::Round($measurement.Sum / 1GB, 2)
            FileCount  = $measurement.Count
            ErrorCount = $scanErrors.Count
        }
    })

# Save folder snapshot
if (@($results).Count -gt 0 -and $null -ne $results) {
    $results | Export-Csv -LiteralPath $reportPath `
        -Append -NoTypeInformation -Encoding UTF8 -ErrorAction Stop

    Write-Host "Folder report saved to: $reportPath" -ForegroundColor Cyan
}
else {
    Write-Host "No subfolders found in the scan path."
}

# Sort and display results
$results |
Sort-Object -Property SizeBytes -Descending |
Select-Object -First $top Name, SizeGB, FileCount, ErrorCount

# Calculate scan duration
$endTime = Get-Date
$duration = $endTime - $startTime

$durationSeconds = [Math]::Round(
    $duration.TotalSeconds, 2
)

# Calculate total scan errors
$totalErrors = 0

foreach ($result in $results) {
    $totalErrors += $result.ErrorCount
}

# Determine scan status
if ($totalErrors -gt 0) {
    $scanStatus = "INCOMPLETE"
}
else {
    $scanStatus = "COMPLETED"
}

# Create scan metadata
$scanRecord = [PSCustomObject]@{
    ScanId          = $scanId
    Timestamp       = $timestamp
    ScanPath        = $scanPath
    FolderCount     = $results.Count
    ErrorCount      = $totalErrors
    DurationSeconds = $durationSeconds
    Status          = $scanStatus
}

# Save scan metadata
$scanRecord | Export-Csv `
    -LiteralPath $scanReportPath `
    -Append `
    -NoTypeInformation `
    -Encoding UTF8 `
    -ErrorAction Stop

Write-Host "Scan metadata saved to: $scanReportPath" `
    -ForegroundColor Cyan

Write-Host "Scan duration: $durationSeconds seconds"