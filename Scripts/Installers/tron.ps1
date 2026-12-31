# =====================================================
# RMPIT Tron Installer
# Downloads the newest TronScript from its official site,
# checks the file, and installs it for the toolkit.
# Does not run Tron.
# =====================================================

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$RepoURL = "https://bmrf.org/repos/tron"     # Official site, also used by Tron's own updater
$BaseDir = "C:\ProgramData\RMPIT"
$TronDir = "$BaseDir\tron"                   # The launcher's Run Tron button looks here
$WorkDir = "$BaseDir\tron_download"
$Package = "$WorkDir\tron.exe"
$VersionFile = "$TronDir\rmpit-version.txt"  # Remembers which release is installed
$Install = $true

try {
    # Start with an empty work folder
    if (Test-Path $WorkDir) { Remove-Item $WorkDir -Recurse -Force }
    New-Item -Path $WorkDir -ItemType Directory -Force | Out-Null

    # The checksum file lists each release as: size,sha256,Tron v1.2.3 (2025-01-31).exe
    Write-Host "Looking for the newest version of Tron..." -ForegroundColor Cyan
    Invoke-WebRequest "$RepoURL/sha256sums.txt" -OutFile "$WorkDir\sha256sums.txt" -UseBasicParsing
    $releases = foreach ($line in Get-Content "$WorkDir\sha256sums.txt") {
        if ($line -match '^(\d+),([0-9a-fA-F]{64}),(Tron v([\d.]+) \((\d{4}-\d{2}-\d{2})\)\.exe)\s*$') {
            [pscustomobject]@{ Size = [long]$Matches[1]; Hash = $Matches[2]; File = $Matches[3]; Version = [version]$Matches[4]; Date = $Matches[5] }
        }
    }
    $latest = $releases | Sort-Object Version, Date | Select-Object -Last 1
    if (-not $latest) { throw "Could not find a Tron version on the official site." }

    if ((Test-Path "$TronDir\tron.bat") -and (Test-Path $VersionFile) -and "$(Get-Content $VersionFile)".Trim() -eq $latest.File) {
        Write-Host "You already have the newest version (v$($latest.Version), $($latest.Date))." -ForegroundColor Green
        $Install = (Read-Host "Install it again anyway? (y/N)") -eq "y"
    }

    if ($Install) {
        Write-Host ("Downloading Tron v{0} ({1:N0} MB)..." -f $latest.Version, ($latest.Size / 1MB)) -ForegroundColor Cyan
        $url = "$RepoURL/$([uri]::EscapeDataString($latest.File))"
        # curl.exe comes with Windows and is much faster than Invoke-WebRequest for big files
        & "$env:SystemRoot\System32\curl.exe" --fail --location --retry 3 --progress-bar --output $Package $url
        if ($LASTEXITCODE -ne 0) { throw "The download failed (curl error $LASTEXITCODE)." }

        Write-Host "Checking the download..." -ForegroundColor Cyan
        if ((Get-FileHash $Package -Algorithm SHA256).Hash -ne $latest.Hash) {
            throw "The download is damaged or was changed. It was not installed. Please try again."
        }

        Write-Host "Unpacking..." -ForegroundColor Cyan
        $unpack = Start-Process $Package -ArgumentList "-y", "-o$WorkDir\files" -Wait -PassThru
        if ($unpack.ExitCode -ne 0) { throw "Unpacking failed (error $($unpack.ExitCode))." }
        if (-not (Test-Path "$WorkDir\files\tron\tron.bat")) {
            throw "tron.bat is missing after unpacking. Antivirus may have removed it."
        }

        # The new copy is ready, so replace the old one
        if (Test-Path $TronDir) { Remove-Item $TronDir -Recurse -Force }
        Move-Item "$WorkDir\files\tron" $TronDir
        Set-Content $VersionFile $latest.File

        Write-Host "`nTron v$($latest.Version) is installed." -ForegroundColor Green
        Write-Host "Restart the PC before you click Run Tron."
    }
}
catch {
    Write-Host "`nTron was not installed." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}
finally {
    Remove-Item $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Pause
