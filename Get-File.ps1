[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$url,
    [Parameter()][string]$dest = '.\',
    [Parameter()][switch]$UseBITS
)

$start = Get-Date

# Normalize destination path (handles empty string safely, unlike Substring-based check)
$dest = $dest.TrimEnd('\') + '\'
if (!(Test-Path $dest)) {
    New-Item $dest -ItemType Directory -Force | Out-Null
}

$file = [System.IO.Path]::GetFileName([System.Net.WebUtility]::UrlDecode($url)).Replace('&amp;', '&')

if ([string]::IsNullOrWhiteSpace($file)) {
    Write-Error "Could not determine a filename from the URL: $url"
    exit 1
}

$destPath = Join-Path $dest $file

if (!(Test-Path -LiteralPath $destPath)) {
    Write-Host "Getting $file"
    try {
        if ($UseBITS) {
            Import-Module BitsTransfer -ErrorAction Stop
            Start-BitsTransfer -Source $url -Destination $destPath -ErrorAction Stop
        } else {
            Invoke-WebRequest $url -OutFile $destPath -ErrorAction Stop
        }
    } catch {
        Write-Error "Failed to download $url : $($_.Exception.Message)"
        exit 1
    }
} else {
    Write-Host "$file already exists, skipping."
}

[gc]::Collect()
$end = Get-Date
$elapsed = $end - $start

Write-Host "Done! $elapsed" -ForegroundColor Green
