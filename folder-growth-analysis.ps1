# Folder Growth Analysis

param(
    [string]$path = [Environment]::GetFolderPath('Desktop'),

    [ValidateRange(1, 10000)]
    [int]$top = 10
)

$reportPath = Join-Path $PSScriptRoot "reports\folder_usage.csv"
$scanReportPath = Join-Path $PSScriptRoot "reports\folder_scans.csv"

if (-not (Test-Path -LiteralPath $scanReportPath -PathType Leaf)) {
    throw "Scan metadata report not found."
}

if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    Write-Error "Directory not found: $path"
    return
}

$scanPath = (Resolve-Path -LiteralPath $path).Path


# Read scan metadata
$scanHistory = @(
    Import-Csv -LiteralPath $scanReportPath -ErrorAction Stop |
    Where-Object { $_.ScanPath -eq $scanPath }
)

# Check snapshot count
if ($scanHistory.Count -lt 2) {
    Write-Warning "At least two snapshots are required."
    return
}

# Select latest scan metadata
$previousMetadata = $scanHistory[-2]
$currentMetadata = $scanHistory[-1]

# Read folder measurements
$history = @()

if (Test-Path -LiteralPath $reportPath -PathType Leaf) {
    $history = @(
        Import-Csv -LiteralPath $reportPath -ErrorAction Stop |
        Where-Object { $_.ScanPath -eq $scanPath }
    )
}

# Select previous snapshot
$previousScan = @(
    $history |
    Where-Object {
        $_.ScanId -eq $previousMetadata.ScanId
    }
)

# Select current snapshot
$currentScan = @(
    $history |
    Where-Object {
        $_.ScanId -eq $currentMetadata.ScanId
    }
)

# Validate snapshot integrity
if (
    $previousScan.Count -ne [int]$previousMetadata.FolderCount -or
    $currentScan.Count -ne [int]$currentMetadata.FolderCount
) {
    throw "Snapshot data integrity check failed."
}

# Create lookup table for previous snapshot
$previousFolders = @{}

foreach ($folder in $previousScan) {
    $previousFolders[$folder.Path] = $folder
}

# Create lookup table for current snapshot
$currentFolders = @{}

foreach ($folder in $currentScan) {
    $currentFolders[$folder.Path] = $folder
}

# Compare folder sizes
$results = foreach ($folder in $currentScan) {

    if ($previousFolders.ContainsKey($folder.Path)) {

        $previous = $previousFolders[$folder.Path]

        $previousSize = [long]$previous.SizeBytes
        $currentSize = [long]$folder.SizeBytes

        $difference = $currentSize - $previousSize

        if ([int]$previous.ErrorCount -gt 0 -or
            [int]$folder.ErrorCount -gt 0) {

            $status = "INCOMPLETE"
        }
        elseif ($difference -gt 0) {
            $status = "GROWING"
        }
        elseif ($difference -lt 0) {
            $status = "SHRINKING"
        }
        else {
            $status = "UNCHANGED"
        }
    }
    else {
        $previousSize = 0
        $currentSize = [long]$folder.SizeBytes
        $difference = $currentSize

        if ([int]$folder.ErrorCount -gt 0) {
            $status = "INCOMPLETE"
        }
        else {
            $status = "NEW"
        }
    }

    [PSCustomObject]@{
        Name        = $folder.Name
        Path        = $folder.Path
        PreviousMB  = [Math]::Round($previousSize / 1MB, 2)
        CurrentMB   = [Math]::Round($currentSize / 1MB, 2)
        GrowthBytes = $difference
        GrowthMB    = [Math]::Round($difference / 1MB, 2)
        Status      = $status
    }
}

# Detect missing folders
$missingFolders = foreach ($folder in $previousScan) {

    if (-not $currentFolders.ContainsKey($folder.Path)) {

        $previousSize = [long]$folder.SizeBytes

        if (
            $previousMetadata.Status -ne "COMPLETED" -or
            $currentMetadata.Status -ne "COMPLETED"
        ) {
            $missingStatus = "INCOMPLETE"
        }
        else {
            $missingStatus = "MISSING"
        }

        [PSCustomObject]@{
            Name        = $folder.Name
            Path        = $folder.Path
            PreviousMB  = [Math]::Round($previousSize / 1MB, 2)
            CurrentMB   = $null
            GrowthBytes = $null
            GrowthMB    = $null
            Status      = $missingStatus        
        }
    }
}

# Combine comparison results
$results = @(
    $results
    $missingFolders
) | Where-Object { $null -ne $_ }

# Display analysis
Write-Host "Folder Growth Analysis"
Write-Host "------------------------------"
Write-Host "Scan path: $scanPath"
Write-Host "Previous scan: $($previousMetadata.Timestamp)"
Write-Host "Current scan: $($currentMetadata.Timestamp)"
Write-Host "------------------------------"

$results |
Sort-Object -Property GrowthBytes -Descending |
Select-Object -First $top Name, PreviousMB,
CurrentMB, GrowthMB, Status |
Format-Table -AutoSize