# Folder Growth Analysis

param(
    [string]$path = [Environment]::GetFolderPath('Desktop'),

    [ValidateRange(1, 10000)]
    [int]$top = 10
)

$reportPath = Join-Path $PSScriptRoot "reports\folder_usage.csv"

if (-not (Test-Path -LiteralPath $reportPath -PathType Leaf)) {
    Write-Error "Folder report not found."
    return
}

if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    Write-Error "Directory not found: $path"
    return
}

$scanPath = (Resolve-Path -LiteralPath $path).Path


# Read historical folder records
$history = @(
    Import-Csv -LiteralPath $reportPath |
        Where-Object { $_.ScanPath -eq $scanPath }
)

# Get scan IDs in chronological insertion order
$scanIds = @(
    $history |
        Select-Object -ExpandProperty ScanId |
        Select-Object -Unique
)

if ($scanIds.Count -lt 2) {
    Write-Warning "At least two snapshots are required."
    return
}

# Select latest snapshots
$previousScan = @(
    $history |
        Where-Object { $_.ScanId -eq $scanIds[-2] }
)

$currentScan = @(
    $history |
        Where-Object { $_.ScanId -eq $scanIds[-1] }
)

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
        Name = $folder.Name
        Path = $folder.Path
        PreviousMB = [Math]::Round($previousSize / 1MB, 2)
        CurrentMB = [Math]::Round($currentSize / 1MB, 2)
        GrowthBytes = $difference
        GrowthMB = [Math]::Round($difference / 1MB, 2)
        Status = $status
    }
}

# Detect missing folders
$missingFolders = foreach ($folder in $previousScan) {

    if (-not $currentFolders.ContainsKey($folder.Path)) {

        $previousSize = [long]$folder.SizeBytes

        [PSCustomObject]@{
            Name = $folder.Name
            Path = $folder.Path
            PreviousMB = [Math]::Round($previousSize / 1MB, 2)
            CurrentMB = $null
            GrowthBytes = $null
            GrowthMB = $null
            Status = "MISSING"
        }
    }
}

# Combine comparison results
$results = @($results) + @($missingFolders)

# Display analysis
Write-Host "Folder Growth Analysis"
Write-Host "------------------------------"
Write-Host "Scan path: $scanPath"
Write-Host "Previous scan: $($previousScan[0].Timestamp)"
Write-Host "Current scan: $($currentScan[0].Timestamp)"
Write-Host "------------------------------"

$results |
    Sort-Object -Property GrowthBytes -Descending |
    Select-Object -First $top Name, PreviousMB,
        CurrentMB, GrowthMB, Status |
    Format-Table -AutoSize