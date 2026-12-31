# =====================================================
# RMPIT Tor Browser Installer
# Downloads the newest Tor Browser from the Tor Project,
# checks the file, and installs it for all users.
# =====================================================

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$VersionURL = "https://aus1.torproject.org/torbrowser/update_3/release/download-windows-x86_64.json"
$InstallDir = "C:\Program Files\Tor Browser"
$BrowserExe = "$InstallDir\Browser\firefox.exe"     # Tor Browser is based on Firefox and keeps its file name
$Shortcut   = "$env:PUBLIC\Desktop\Tor Browser.lnk"
$Installer  = Join-Path $env:TEMP "tor-browser-install.exe"
$VersionFile = "$InstallDir\Browser\tbb_version.json"   # Comes with Tor Browser
$Install    = $true

try {
    if (Get-Process firefox -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $BrowserExe }) {
        throw "Tor Browser is open. Close it, then try again."
    }

    Write-Host "Looking for the newest version of Tor Browser..." -ForegroundColor Cyan
    $release  = Invoke-RestMethod $VersionURL -UseBasicParsing
    $url      = $release.binary
    $fileName = $url.Split("/")[-1]
    if ($url -notlike "https://dist.torproject.org/*.exe") { throw "The Tor Project sent an unexpected download address." }

    if ((Test-Path $BrowserExe) -and (Test-Path $VersionFile)) {
        $installed = (Get-Content $VersionFile -Raw | ConvertFrom-Json).version
        if ($installed -eq $release.version) {
            Write-Host "You already have the newest version (v$installed)." -ForegroundColor Green
            $Install = (Read-Host "Install it again anyway? (y/N)") -eq "y"
        }
        else { Write-Host "Updating from v$installed to v$($release.version)." }
    }

    if ($Install) {
        # The Tor Project lists the checksum of every file in a release as: sha256  filename
        $sums = Invoke-RestMethod ($url.Substring(0, $url.LastIndexOf("/")) + "/sha256sums-signed-build.txt") -UseBasicParsing
        if ($sums -notmatch "(?m)^([0-9a-fA-F]{64})\s+$([regex]::Escape($fileName))\s*$") { throw "Could not find the checksum for $fileName." }
        $expectedHash = $Matches[1]

        Write-Host "Downloading Tor Browser v$($release.version)..." -ForegroundColor Cyan
        # curl.exe comes with Windows and is much faster than Invoke-WebRequest for big files
        & "$env:SystemRoot\System32\curl.exe" --fail --location --retry 3 --progress-bar --output $Installer $url
        if ($LASTEXITCODE -ne 0) { throw "The download failed (curl error $LASTEXITCODE)." }

        Write-Host "Checking the download..." -ForegroundColor Cyan
        if ((Get-FileHash $Installer -Algorithm SHA256).Hash -ne $expectedHash) {
            throw "The download is damaged or was changed. It was not installed. Please try again."
        }

        Write-Host "Installing..." -ForegroundColor Cyan
        # /D must come last and must not have quotes, even with a space in the path
        $setup = Start-Process $Installer -ArgumentList "/S /D=$InstallDir" -Wait -PassThru
        if ($setup.ExitCode -ne 0) { throw "The installer failed (error $($setup.ExitCode))." }
        if (-not (Test-Path $BrowserExe)) { throw "Tor Browser is missing after the install. Antivirus may have removed it." }

        # This empty file tells Tor Browser to keep each user's data in their own profile.
        # Without it, users who can't write to Program Files can't open the browser.
        New-Item -Path "$InstallDir\Browser\system-install" -ItemType File -Force | Out-Null

        $link = (New-Object -ComObject WScript.Shell).CreateShortcut($Shortcut)
        $link.TargetPath       = $BrowserExe
        $link.WorkingDirectory = "$InstallDir\Browser"
        $link.Description      = "Tor Browser"
        $link.Save()

        Write-Host "`nTor Browser v$($release.version) is installed for all users." -ForegroundColor Green
        Write-Host "There is a shortcut on the desktop."
    }
}
catch {
    Write-Host "`nTor Browser was not installed." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}
finally {
    Remove-Item $Installer -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Pause
