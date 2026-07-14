[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][string]$url,
    [Parameter()][string]$dest = '.\',
    [Parameter()][switch]$UseBITS,
    [Parameter()][switch]$NoRecurse,
    [Parameter()][string[]]$FileTypes,
    [Parameter()][switch]$ListOnly,
    [Parameter()][switch]$FlattenFolders,
    [Parameter()][int]$Wait = 0,
    [Parameter()][int]$MaxDepth = 10,
    [Parameter()][System.Management.Automation.PSCredential]$Credential
)

# Entries that show up in directory-listing pages but aren't real files/folders
$IgnoreNames = @(
    'Name','Size','Last modified','Description','Parent Directory','../',
    '[To Parent Directory]','Parent directory/','#','File Name','File Size',
    '&nbsp;', 'Date'
)

function Get-Dir {
    param(
        $Folder,
        [string]$CurrentUrl,
        [string]$DestFolder,
        [int]$Depth = 0
    )

    if (!$CurrentUrl.EndsWith('/')) { $CurrentUrl += '/' }

    if ($Depth -gt $MaxDepth) {
        Write-Warning "Max depth ($MaxDepth) reached at $CurrentUrl, not recursing further."
        return
    }

    foreach ($link in $Folder.Links) {
        $fname = $link.innerHtml
        $href = $link.href

        if ($IgnoreNames -contains $fname) { continue }
        if ($href -like '?*') { continue }
        if ($href -eq $hostname) { continue }

        try {
            $head = Invoke-WebRequest -Uri "$CurrentUrl$href" -Method Head -Credential $Credential -ErrorAction Stop
        } catch {
            Write-Warning "Could not HEAD $CurrentUrl$href : $($_.Exception.Message)"
            continue
        }

        $contentType = $head.Headers['content-type']

        if ($contentType -like 'text/html*' -and $href.EndsWith('/')) {
            # Treat as a subfolder only if it also looks like one (ends with /)
            if (!$NoRecurse) {
                Write-Host "Navigating to subfolder $CurrentUrl$href"
                try {
                    $subfolder = Invoke-WebRequest -Uri "$CurrentUrl$href" -Credential $Credential -ErrorAction Stop

                    $nextDest = $DestFolder
                    if ($FlattenFolders -eq $false) {
                        $nextDest = Join-Path $DestFolder ($href.TrimEnd('/').Replace('/', '\'))
                    }

                    Get-Dir -Folder $subfolder -CurrentUrl "$CurrentUrl$href" -DestFolder $nextDest -Depth ($Depth + 1)
                } catch {
                    Write-Warning "Error reading $CurrentUrl$href : $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))"
                }
            }
        } else {
            $ext = [System.IO.Path]::GetExtension($href)
            if ($FileTypes -and ($FileTypes -notcontains $ext)) { continue }

            $htmlfile = $href.Replace('&amp;', '&')
            $file = [System.IO.Path]::GetFileName([System.Net.WebUtility]::UrlDecode($href))

            if ([string]::IsNullOrWhiteSpace($file)) { continue }

            $destPath = Join-Path $DestFolder $file

            if (Test-Path -LiteralPath $destPath) { continue }

            if ($ListOnly) {
                "$CurrentUrl$file" | Out-File $script:outfile -Append -Encoding utf8
            } else {
                Write-Host "Getting $CurrentUrl$file"

                $dir = Split-Path $destPath -Parent
                if (!(Test-Path $dir)) {
                    New-Item $dir -ItemType Directory -Force | Out-Null
                }

                try {
                    if ($UseBITS) {
                        Start-BitsTransfer -Source "$CurrentUrl$htmlfile" -Destination $destPath -ErrorAction Stop
                    } else {
                        Invoke-WebRequest -Uri "$CurrentUrl$htmlfile" -OutFile $destPath -Credential $Credential -ErrorAction Stop
                    }
                } catch {
                    Write-Warning "Failed to download $CurrentUrl$htmlfile : $($_.Exception.Message)"
                }

                if ($Wait -gt 0) { Start-Sleep -Seconds $Wait }
            }
        }
    }
}

$start = Get-Date

if ($UseBITS) {
    Import-Module BitsTransfer -ErrorAction Stop
}

$hostname = ([System.Uri]$url).Host

$dest = $dest.TrimEnd('\') + '\'
if (!(Test-Path $dest)) {
    New-Item $dest -ItemType Directory -Force | Out-Null
}

if ($ListOnly) {
    $outfile = Join-Path $dest "$hostname.lst"
    "# Directory listing of $hostname" | Out-File $outfile -Encoding utf8
}

if ($FileTypes) {
    for ($i = 0; $i -lt $FileTypes.Length; $i++) {
        if (!$FileTypes[$i].StartsWith('.')) {
            $FileTypes[$i] = ".$($FileTypes[$i])"
        }
    }
}

try {
    $folder = Invoke-WebRequest -Uri $url -Credential $Credential -ErrorAction Stop
} catch {
    Write-Error "Could not fetch starting URL $url : $($_.Exception.Message)"
    exit 1
}

Get-Dir -Folder $folder -CurrentUrl $url -DestFolder $dest -Depth 0

[gc]::Collect()
$end = Get-Date
$elapsed = $end - $start

Write-Host "Done! $elapsed" -ForegroundColor Green
