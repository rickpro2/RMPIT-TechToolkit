# =====================================================
# RMPIT Windows Repair
# Repairs damaged Windows system files with Microsoft's
# built-in tools. Does not touch personal files or apps.
# =====================================================

$identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "This script requires administrator privileges." -ForegroundColor Red
    Pause
    exit
}

Write-Host "RMPIT Windows Repair" -ForegroundColor Cyan
Write-Host "This can take 30 minutes or more, and may look stuck at times."
Write-Host "Please leave this window open until it finishes."

# DISM goes first, because SFC repairs files using the copy that DISM fixes
Write-Host "`nStep 1 of 2: Repairing the Windows image (DISM)..." -ForegroundColor Cyan
& "$env:SystemRoot\System32\Dism.exe" /Online /Cleanup-Image /RestoreHealth
$dismCode = $LASTEXITCODE

Write-Host "`nStep 2 of 2: Checking system files (SFC)..." -ForegroundColor Cyan
& "$env:SystemRoot\System32\sfc.exe" /scannow

Write-Host "`n====================================="
if ($dismCode -eq 0 -or $dismCode -eq 3010) {
    Write-Host "Step 1: The Windows image is healthy or was repaired." -ForegroundColor Green
}
else {
    Write-Host "Step 1: DISM could not finish (error $dismCode)." -ForegroundColor Yellow
    Write-Host "        Check the internet connection, then run this again."
}
Write-Host "Step 2: See the SFC message above for its result."
Write-Host "`nIf anything was repaired, restart the PC."
Write-Host "Logs: $env:SystemRoot\Logs\DISM\dism.log and $env:SystemRoot\Logs\CBS\CBS.log"
Write-Host "====================================="

Pause
