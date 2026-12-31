# =====================================================
# RMPIT PC Info Report
# Collects details about this PC and saves them to a text file.
# Read only: the only thing it writes is the report.
# =====================================================

$ReportDir  = Join-Path $env:ProgramData "RMPIT\Reports"
$ReportFile = Join-Path $ReportDir ("{0}_{1}.txt" -f $env:COMPUTERNAME, (Get-Date -Format "yyyy-MM-dd_HHmmss"))
$Report     = New-Object System.Collections.Generic.List[string]

function Add-Line($Label, $Value) {
    if ([string]::IsNullOrWhiteSpace("$Value")) { $Value = "Not available" }
    $Report.Add(("  {0,-17} {1}" -f "$($Label.TrimEnd(':')):", "$Value".Trim()))
}

# Runs one part of the report. If it fails, the rest still runs.
function Add-Section($Title, [scriptblock]$Content) {
    Write-Host "Checking $Title..." -ForegroundColor Cyan
    $Report.Add("")
    $Report.Add($Title.ToUpper())
    $Report.Add("-" * 60)
    $before = $Report.Count
    try {
        . $Content
        if ($Report.Count -eq $before) { $Report.Add("  None found") }
    }
    catch { $Report.Add("  Could not read this: $($_.Exception.Message)") }
}

function Format-Size($Bytes) {
    if (-not $Bytes) { return "Unknown size" }
    if ($Bytes -ge 1TB) { return "{0:N2} TB" -f ($Bytes / 1TB) }
    "{0:N0} GB" -f ($Bytes / 1GB)
}

# Any error inside a section is caught by Add-Section
$ErrorActionPreference = "Stop"

$Report.Add("RMPIT PC INFO REPORT")
$Report.Add("Created $(Get-Date -Format 'yyyy-MM-dd HH:mm')")

Add-Section "Computer" {
    $system = Get-CimInstance Win32_ComputerSystem
    $bios   = Get-CimInstance Win32_BIOS
    Add-Line "Name"          $system.Name
    Add-Line "Manufacturer"  $system.Manufacturer
    Add-Line "Model"         $system.Model
    Add-Line "Serial number" $bios.SerialNumber
    Add-Line "BIOS version"  $bios.SMBIOSBIOSVersion
    Add-Line "Signed-in user" $system.UserName
    if ($system.PartOfDomain) { Add-Line "Domain" $system.Domain } else { Add-Line "Workgroup" $system.Workgroup }
}

Add-Section "Windows" {
    $os      = Get-CimInstance Win32_OperatingSystem
    $version = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
    Add-Line "Edition"      $os.Caption
    Add-Line "Version"      "$($version.DisplayVersion) (build $($os.BuildNumber).$($version.UBR))"
    Add-Line "Installed"    $os.InstallDate.ToString("yyyy-MM-dd")
    Add-Line "Last restart" $os.LastBootUpTime.ToString("yyyy-MM-dd HH:mm")
}

Add-Section "Windows activation" {
    # This ID is the same for Windows on every PC
    $license = Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" |
        Select-Object -First 1
    if ($license) {
        $names  = "Not activated", "Activated", "Grace period", "Grace period", "Not genuine", "Not activated", "Grace period"
        $status = $names[[int]$license.LicenseStatus]
        Add-Line "Status"       $status
        Add-Line "License type" $license.Description
    }
    else { Add-Line "Status" "No product key installed" }
}

Add-Section "Processor and memory" {
    foreach ($cpu in @(Get-CimInstance Win32_Processor)) {
        Add-Line "Processor" "$("$($cpu.Name)".Trim()) ($($cpu.NumberOfCores) cores)"
    }
    $sticks = @(Get-CimInstance Win32_PhysicalMemory)
    Add-Line "Memory" (Format-Size ($sticks | Measure-Object Capacity -Sum).Sum)
    foreach ($stick in $sticks) {
        Add-Line "  $($stick.DeviceLocator)" "$(Format-Size $stick.Capacity) at $($stick.Speed) MT/s"
    }
}

Add-Section "Graphics" {
    foreach ($gpu in @(Get-CimInstance Win32_VideoController)) { Add-Line "Graphics card" $gpu.Name }
}

Add-Section "Drives" {
    foreach ($disk in @(Get-PhysicalDisk)) {
        Add-Line "Drive" "$($disk.FriendlyName), $(Format-Size $disk.Size), $($disk.MediaType)"
        Add-Line "  Health" $disk.HealthStatus
    }
}

Add-Section "Free space" {
    foreach ($volume in @(Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3")) {
        Add-Line "Drive $($volume.DeviceID)" "$(Format-Size $volume.FreeSpace) free of $(Format-Size $volume.Size)"
    }
}

Add-Section "Drive encryption" {
    foreach ($volume in @(Get-BitLockerVolume)) {
        Add-Line "Drive $($volume.MountPoint)" "$("$($volume.VolumeStatus)" -creplace '(?<=[a-z])(?=[A-Z])', ' '), protection $("$($volume.ProtectionStatus)".ToLower())"
    }
}

Add-Section "Antivirus" {
    foreach ($av in @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct)) {
        Add-Line "Installed" $av.displayName
    }
}

Add-Section "Network" {
    foreach ($nic in @(Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "IPEnabled=TRUE")) {
        Add-Line "Adapter"     $nic.Description
        Add-Line "  IP address"  (@($nic.IPAddress) -join ", ")
        Add-Line "  Gateway"     (@($nic.DefaultIPGateway) -join ", ")
        Add-Line "  DNS"         (@($nic.DNSServerSearchOrder) -join ", ")
        Add-Line "  MAC address" $nic.MACAddress
    }
}

# Show the report, then save it
Write-Host ""
$Report | ForEach-Object { Write-Host $_ }
Write-Host ""

try {
    New-Item -Path $ReportDir -ItemType Directory -Force | Out-Null
    Set-Content -Path $ReportFile -Value $Report -Encoding UTF8
    Write-Host "Report saved to: $ReportFile" -ForegroundColor Green
    Start-Process notepad.exe -ArgumentList "`"$ReportFile`""
}
catch {
    Write-Host "Could not save the report: $($_.Exception.Message)" -ForegroundColor Red
}

Pause
