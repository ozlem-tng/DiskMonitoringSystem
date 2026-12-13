# Folder Size Analysis

$path = [Environment]::GetFolderPath('Desktop')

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
Select-Object -First 10 Name, SizeGB, FileCount