# Folder Size Analysis

param(
    [string]$path = [Environment]::GetFolderPath('Desktop'),
    [int]$top = 10
)
if (-not (Test-Path -LiteralPath $path -PathType Container)) {
    Write-Error "Directory not found: $path"
    return
}


$startTime = Get-Date

$folders = Get-ChildItem -LiteralPath $path -Directory

$results = foreach ($folder in $folders) {

    # Skip directory links
    if ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        continue
    }

    # Calculate folder size
    $measurement = Get-ChildItem -LiteralPath $folder.FullName `
        -Recurse -File -Force -ErrorAction SilentlyContinue |
    Measure-Object -Property Length -Sum

    # Create folder object
    [PSCustomObject]@{
        Name      = $folder.Name
        Path      = $folder.FullName
        SizeBytes = $measurement.Sum
        SizeGB    = [Math]::Round($measurement.Sum / 1GB, 2)
        FileCount = $measurement.Count
    }
}

# Sort and display results
$results |
Sort-Object -Property SizeBytes -Descending |
Select-Object -First $top Name, SizeGB, FileCount

$endTime = Get-Date

$duration = $endTime - $startTime

Write-Host "Scan duration: $([Math]::Round($duration.TotalSeconds, 2)) seconds"