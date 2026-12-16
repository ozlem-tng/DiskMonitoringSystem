
# CSV Report Retention

param(
    [ValidateRange(1, 3650)]
    [int]$retentionDays = 30,

    [switch]$preview
)

$ErrorActionPreference = "Stop"

$reportDirectory = Join-Path $PSScriptRoot "reports"

$diskReportPath = Join-Path $reportDirectory "disk_usage.csv"
$folderReportPath = Join-Path $reportDirectory "folder_usage.csv"
$scanReportPath = Join-Path $reportDirectory "folder_scans.csv"

$cutoffDate = (Get-Date).AddDays(-$retentionDays)

function Get-RecordDate {
    param([string]$timestamp)

    return [datetime]::ParseExact(
        $timestamp,
        "yyyy-MM-dd HH:mm:ss",
        [System.Globalization.CultureInfo]::InvariantCulture
    )
}

function Save-FilteredReport {
    param(
        [string]$filePath,
        [array]$originalRecords,
        [array]$remainingRecords
    )

    $removedCount = $originalRecords.Count - $remainingRecords.Count

    Write-Host "$(Split-Path $filePath -Leaf): $removedCount records to remove."

    if ($preview -or $removedCount -eq 0) {
        return
    }

    $tempPath = "$filePath.tmp"

    try {
        if ($remainingRecords.Count -gt 0) {
            $remainingRecords | Export-Csv `
                -LiteralPath $tempPath `
                -NoTypeInformation `
                -Encoding UTF8
        }
        else {
            Get-Content -LiteralPath $filePath -TotalCount 1 |
            Set-Content -LiteralPath $tempPath -Encoding UTF8
        }

        $replacementBackup = "$filePath.bak"

        [IO.File]::Replace(
            $tempPath,
            $filePath,
            $replacementBackup
        )
    }
    finally {
        if (Test-Path -LiteralPath $tempPath) {
            Remove-Item -LiteralPath $tempPath
        }
    }
}

# Disk report retention
if (Test-Path -LiteralPath $diskReportPath -PathType Leaf) {

    $diskRecords = @(Import-Csv -LiteralPath $diskReportPath)

    $remainingDiskRecords = @(
        $diskRecords | Where-Object {
            (Get-RecordDate $_.Timestamp) -ge $cutoffDate
        }
    )

    Save-FilteredReport `
        -filePath $diskReportPath `
        -originalRecords $diskRecords `
        -remainingRecords $remainingDiskRecords
}

# Folder snapshot retention
if (Test-Path -LiteralPath $scanReportPath -PathType Leaf) {

    $scanRecords = @(Import-Csv -LiteralPath $scanReportPath)

    $remainingScans = @(
        $scanRecords | Where-Object {
            (Get-RecordDate $_.Timestamp) -ge $cutoffDate
        }
    )

    $retainedScanIds = @{}

    foreach ($scan in $remainingScans) {
        $retainedScanIds[$scan.ScanId] = $true
    }

    Save-FilteredReport `
        -filePath $scanReportPath `
        -originalRecords $scanRecords `
        -remainingRecords $remainingScans

    if (Test-Path -LiteralPath $folderReportPath -PathType Leaf) {

        $folderRecords = @(Import-Csv -LiteralPath $folderReportPath)

        $remainingFolders = @(
            $folderRecords | Where-Object {
                $retainedScanIds.ContainsKey($_.ScanId)
            }
        )

        Save-FilteredReport `
            -filePath $folderReportPath `
            -originalRecords $folderRecords `
            -remainingRecords $remainingFolders
    }
}

Write-Host "Report retention completed." -ForegroundColor Green
