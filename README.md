# Download Menu Scripts

Interactive category-based file downloader menus, built around `wget`.

![open-dir-downloader Architecture](docs/architecture.svg)

<details>
<summary>Technical Architecture &amp; Audit Flowchart (Mermaid)</summary>

```mermaid
flowchart TB
    subgraph Entry["1. Entry & Interface (PowerShell/Batchfile)"]
        UI["Root Entry"]
    end
    subgraph Core["2. Audited Code Modules"]
        Logic["docs"]
    end
    subgraph Data["3. State, Assets & Integrations"]
        Store["Local Runtime"]
        Audit["[AUDIT] No automated test suite detected"]
    end
    UI -->|"Invokes / Events"| Logic
    Logic -->|"Reads / Writes"| Store
    Logic -.->|"Audit Finding"| Audit
```

</details>

## Files

- `download_menu.bat` — Windows batch menu version (wraps wget)
- `download_menu.sh` — Bash menu version (wraps wget)
- `Get-File.ps1` — PowerShell: download a single file
- `Get-DirRecursive.ps1` — PowerShell: recursively mirror an open directory listing

## What they do

`download_menu.bat` / `download_menu.sh` present a menu of file categories
(pictures, music, video, ebooks, software, custom), prompt for a source URL,
then run `wget` with an appropriate `--accept` extension filter for that
category.

`Get-File.ps1` downloads a single URL to a destination folder, optionally
using BITS for resumable/background transfers.

`Get-DirRecursive.ps1` crawls an Apache/nginx-style directory listing page,
recursing into subfolders and downloading files that match an optional
extension whitelist, mirroring the remote folder structure locally.

## Usage

### Windows (batch)
```
download_menu.bat
```

### Linux/macOS (bash)
```
chmod +x download_menu.sh
./download_menu.sh
```

### PowerShell — single file
```powershell
.\Get-File.ps1 -url "https://example.com/file.zip" -dest ".\downloads\"
```

### PowerShell — recursive directory
```powershell
.\Get-DirRecursive.ps1 -url "https://example.com/files/" -dest ".\mirror\" `
    -FileTypes txt,pdf -MaxDepth 5 -Wait 1
```

Use `-ListOnly` to generate a list of matching file URLs without downloading
them, `-NoRecurse` to fetch only the top-level page, and `-UseBITS` for
resumable background transfers on Windows.

## Notes / fixes applied

- All shell variables are properly quoted to avoid word-splitting issues.
- Fixed a `tar|rar` typo in the software category (was matching a literal
  pipe character instead of two separate extensions).
- Downloads preserve the site's folder structure by default (no forced
  flattening), reducing the risk of same-named files overwriting each other.
- `--no-clobber` / existing-file checks used throughout so re-running is
  safe and won't re-download existing files.
- A short wait between requests (`--wait=1 --random-wait` / `-Wait`) is used
  to be polite to servers.
- PowerShell scripts no longer silently swallow errors — failures are now
  reported instead of using `-ErrorAction SilentlyContinue`.
- `Get-DirRecursive.ps1` has a configurable max recursion depth (`-MaxDepth`)
  to avoid runaway/unbounded crawls, and only treats a link as a folder if it
  both returns an HTML content-type *and* ends with `/` (reduces false
  positives on actual `.html` files).
- Always make sure you have permission to download from the site in question
  and that you're complying with its terms of service / robots.txt.
