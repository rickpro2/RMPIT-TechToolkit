
<# 
.NAME
    RMPIT Win11 Toolkit
.SYNOPSIS
    Scripts to help windows 11 installations
.DESCRIPTION
    This is a list of scripts to help make windows better.

#>

Add-Type -AssemblyName System.Windows.Forms
[System.Windows.Forms.Application]::EnableVisualStyles()

# =====================================================
# Version and Update Check
# For each release, change this number, version.txt and CHANGELOG.md.
# =====================================================

$ToolkitVersion = "4.0.0"

# Normally everything comes from main. To test another branch before merging it,
# set $env:RMPIT_BRANCH to its name before opening the toolkit.
$ToolkitBranch  = if ($env:RMPIT_BRANCH) { $env:RMPIT_BRANCH } else { "main" }
$ToolkitRoot    = "https://raw.githubusercontent.com/rickpro2/RMPIT-TechToolkit/$ToolkitBranch"

# If GitHub has a newer version, open that one instead of this copy.
# RMPIT_UPDATED makes sure this happens only once.
if (-not $env:RMPIT_UPDATED) {
    $NewLauncher = $null
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $LatestVersion = "$(Invoke-RestMethod "$ToolkitRoot/version.txt" -UseBasicParsing -TimeoutSec 5)".Trim()
        if ([version]$LatestVersion -gt [version]$ToolkitVersion) {
            Write-Host "Updating RMPIT Tech Toolkit from v$ToolkitVersion to v$LatestVersion..."
            $NewLauncher = Invoke-RestMethod "$ToolkitRoot/Launcher/RMPIT-Launcher.ps1" -UseBasicParsing -TimeoutSec 15
        }
    }
    catch { }   # No internet or no version file: keep using this copy

    if ($NewLauncher) {
        $env:RMPIT_UPDATED = "1"
        Invoke-Expression $NewLauncher
        return
    }
}

# =====================================================
# RMPIT Toolkit Script Runner
# Supports PS1 / BAT / CMD / EXE
# Auto Admin Elevation + Auto Cleanup
# =====================================================

function Run-RMPITScript {

param(
    [string]$ScriptName,
    [string]$RepoURL
)

$LocalFile = "$env:TEMP\$ScriptName"
$WebFile   = "$RepoURL/$ScriptName"

try {

    # Download Script
    Invoke-WebRequest $WebFile -OutFile $LocalFile -UseBasicParsing

}
catch {

    [System.Windows.Forms.MessageBox]::Show("Failed to download script:`n$WebFile","Download Error")
    return

}

$Extension = [System.IO.Path]::GetExtension($ScriptName)

switch ($Extension) {

    ".ps1" {

        Start-Process powershell.exe `
        -Verb RunAs `
        -ArgumentList "-ExecutionPolicy Bypass -NoProfile -Command `"& '$LocalFile'; Remove-Item '$LocalFile' -Force`""

    }

    ".bat" {

    Start-Process cmd.exe `
    -Verb RunAs `
    -Wait `
    -ArgumentList "/c `"$LocalFile`""

    Remove-Item $LocalFile -Force
    }

    ".cmd" {

        Start-Process cmd.exe `
        -Verb RunAs `
        -ArgumentList "/c `"$LocalFile && del $LocalFile`""

    }

    ".exe" {

        Start-Process $LocalFile -Verb RunAs
    }

    default {

        Start-Process $LocalFile -Verb RunAs

    }

}

}

# =====================================================
# GitHub Script Locations
# =====================================================

$ScriptsRoot = "$ToolkitRoot/Scripts"

$ActivationRepo = "$ScriptsRoot/Activation"
$AppsRepo       = "$ScriptsRoot/Installers"
$ToolsRepo     = "$ScriptsRoot/Tools"
$TestingRepo     = "$ScriptsRoot/testing"

#region Activation
# Windows Activation 1
function ActivateWindows1 {
Run-RMPITScript "ActivateWindows1.ps1" $ActivationRepo
}

# Windows Activation 2
function ActivateWindows2 {
Run-RMPITScript "ActivateWindows2.ps1" $ActivationRepo
}

# Offcie 365 Activation
function ActivateOffice {
Run-RMPITScript "Activate-Office.bat" $ActivationRepo
}
#endregion

#region Installers
# Apps Installer 1
function apps1 {
Run-RMPITScript "apps-install.ps1" $AppsRepo
}

# Apps Installer 2
function apps2 {
Run-RMPITScript "apps-install2.ps1" $AppsRepo
}

# Apps Installer 3
function apps3 {
Run-RMPITScript "apps-install3.ps1" $AppsRepo
}

# The Onion Browser
function OnionBrowser {
Run-RMPITScript "tor.ps1" $AppsRepo
}

#endregion

#region Tools
# Chris Titus Windows Tool
function CTWT {
Run-RMPITScript "CTWT.ps1" $ToolsRepo
}

# SystemMaintenance
# Runs a system restore point and run Disk Clean-up
function SystemMaintenance {
Run-RMPITScript "SystemMaintenance.ps1" $ToolsRepo
}

# Time
# Put's Seconds on time
function time {
Run-RMPITScript "time.ps1" $ToolsRepo
}

# PC Info Report
# Saves the PC's details to a text file
function PCInfo {
Run-RMPITScript "PCInfo.ps1" $ToolsRepo
}

# Windows Repair
# Runs DISM and SFC
function WindowsRepair {
Run-RMPITScript "WindowsRepair.ps1" $ToolsRepo
}


#endregion

#region Tron
# Install / Update Tron Script
function Install-Tron {
Run-RMPITScript "tron.ps1" $AppsRepo
}

# Run  Script
function Run-Tron {

    $TronDir = "C:\ProgramData\RMPIT\tron"
    $TronBat = Join-Path $TronDir "tron.bat"

    if (!(Test-Path $TronBat)) {
        [System.Windows.Forms.MessageBox]::Show("Tron is not installed. Please install it first.","Missing")
        return
    }

    $result = [System.Windows.Forms.MessageBox]::Show(
        "Restart the PC before running Tron, so pending updates can finish.`n`nTronScript can take several hours to complete.`n`nContinue?",
        "Run TronScript",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )

    if ($result -ne "Yes") { return }

    Start-Process -FilePath $TronBat -WorkingDirectory $TronDir -Verb RunAs
}
#endregion

# =====================================================
# User Interface
# To add a button, add one line to a section below.
# Tip is the description shown when hovering (`n starts a new line).
# Sizes and positions are worked out automatically.
# =====================================================

$Sections = @(
    @{ Title = "Activation"; Buttons = @(
        @{ Text = "Activate Windows 1"; Tip = "Opens the Windows activation menu.`nAlways downloads the latest version."; Click = { ActivateWindows1 } }
        @{ Text = "Activate Windows 2"; Tip = "Opens the same Windows activation menu.`nUses a fixed version. Try this if option 1 does not work."; Click = { ActivateWindows2 } }
        @{ Text = "Activate Office";    Tip = "Opens the Microsoft Office activation menu."; Click = { ActivateOffice } }
    ) }
    @{ Title = "Installers"; Buttons = @(
        @{ Text = "Apps 1";             Tip = "Installs the full set of apps:`nChrome, VLC, 7-Zip, Notepad++, Zoom, Acrobat Reader, Office,`nWinget-AutoUpdate, WiGUI, Open-Shell, RustDesk, WinRAR,`nTelegram, Surfshark, AllDup and Rufus."; Click = { apps1 } }
        # @{ Text = "Apps 2";           Tip = "Extended app bundle"; Click = { apps2 } }
        @{ Text = "Apps 3";             Tip = "Installs the basic apps only:`nChrome, WinRAR, VLC, Zoom, Acrobat Reader and Office."; Click = { apps3 } }
        @{ Text = "Tor Browser";        Tip = "Installs or updates Tor Browser for all users`nand adds a desktop shortcut."; Click = { OnionBrowser } }
    ) }
    @{ Title = "Tools"; Buttons = @(
        @{ Text = "PC Info Report";     Tip = "Saves this PC's model, serial number, Windows version,`nactivation, memory, drive health and network details to a file.`nChanges nothing on the PC."; Click = { PCInfo } }
        @{ Text = "Windows Repair";     Tip = "Repairs damaged Windows system files (DISM and SFC).`nNeeds internet. Can take 30 minutes or more."; Click = { WindowsRepair } }
        @{ Text = "Chris Titus Tool";   Tip = "Opens the Chris Titus Windows Tool`nfor installing apps, tweaks and fixes."; Click = { CTWT } }
        @{ Text = "System Maintenance"; Tip = "Creates a restore point, runs Disk Clean-up, deletes temp files,`nempties the Recycle Bin and resets the network connection."; Click = { SystemMaintenance } }
        @{ Text = "Time && Auto Arrange"; Tip = "Shows seconds on the taskbar clock`nand auto arranges the desktop icons.`nRestarts Explorer, so the screen may flicker."; Click = { time } }
    ) }
    @{ Title = "Testing"; Buttons = @(
        @{ Text = "Install / Update Tron"; Tip = "Installs the newest TronScript from its official site (about 430 MB).`nSkips the download if you already have it.`nDoes not run it."; Click = { Install-Tron } }
        @{ Text = "Run Tron";           Tip = "Runs the TronScript cleanup. Install it first.`nCan take several hours. Asks before it starts."; Click = { Run-Tron } }
    ) }
)

# Layout, in pixels
$Margin       = 24
$HeaderHeight = 88
$CardWidth    = 226
$CardPadding  = 16
$TitleHeight  = 60
$ButtonHeight = 40
$ButtonGap    = 10
$FooterHeight = 34

# Colors, taken from the RMPIT logo
$Blue       = [System.Drawing.ColorTranslator]::FromHtml("#265CFF")
$BlueHover  = [System.Drawing.ColorTranslator]::FromHtml("#1846D2")
$BlueDown   = [System.Drawing.ColorTranslator]::FromHtml("#1238AB")
$Orange     = [System.Drawing.ColorTranslator]::FromHtml("#FFA64D")
$Background = [System.Drawing.ColorTranslator]::FromHtml("#EEF1F7")
$TextDark   = [System.Drawing.ColorTranslator]::FromHtml("#1B2440")
$TextMuted  = [System.Drawing.ColorTranslator]::FromHtml("#5C667F")
$Red        = [System.Drawing.ColorTranslator]::FromHtml("#C01425")
$White      = [System.Drawing.Color]::White

function New-UIFont($Size, $Style = "Regular") {
    New-Object System.Drawing.Font("Segoe UI", $Size, [System.Drawing.FontStyle]$Style, [System.Drawing.GraphicsUnit]::Pixel)
}

function New-UILabel($Text, $X, $Y, $Width, $Height, $Font, $Color, $Align) {
    $label           = New-Object System.Windows.Forms.Label
    $label.Text      = $Text
    $label.Location  = New-Object System.Drawing.Point($X, $Y)
    $label.Size      = New-Object System.Drawing.Size($Width, $Height)
    $label.Font      = $Font
    $label.ForeColor = $Color
    $label.TextAlign = [System.Drawing.ContentAlignment]$Align
    $label
}

function New-UIPanel($X, $Y, $Width, $Height, $Color) {
    $panel           = New-Object System.Windows.Forms.Panel
    $panel.Location  = New-Object System.Drawing.Point($X, $Y)
    $panel.Size      = New-Object System.Drawing.Size($Width, $Height)
    $panel.BackColor = $Color
    $panel
}

# Every card is as tall as the section with the most buttons
$MaxButtons = ($Sections | ForEach-Object { $_.Buttons.Count } | Measure-Object -Maximum).Maximum
$CardHeight = $TitleHeight + ($MaxButtons * ($ButtonHeight + $ButtonGap)) - $ButtonGap + $CardPadding
$FormWidth  = $Margin + ($Sections.Count * ($CardWidth + $Margin))
$FormHeight = $HeaderHeight + $Margin + $CardHeight + $FooterHeight

$RMPITTechToolkit                 = New-Object System.Windows.Forms.Form
$RMPITTechToolkit.Text            = "RMPIT Tech Toolkit"
$RMPITTechToolkit.AutoScaleMode   = "None"
$RMPITTechToolkit.ClientSize      = New-Object System.Drawing.Size($FormWidth, $FormHeight)
$RMPITTechToolkit.FormBorderStyle = "FixedSingle"
$RMPITTechToolkit.MaximizeBox     = $false
$RMPITTechToolkit.StartPosition   = "CenterScreen"
$RMPITTechToolkit.BackColor       = $Background

# The window still opens if the icon can't be downloaded
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $iconBytes  = (New-Object System.Net.WebClient).DownloadData("https://raw.githubusercontent.com/rickpro2/RMPIT-TechToolkit/main/favicon.ico")
    $iconStream = New-Object System.IO.MemoryStream(,$iconBytes)
    $RMPITTechToolkit.Icon = New-Object System.Drawing.Icon($iconStream)
}
catch { }

# Header
$Header              = New-UIPanel 0 0 $FormWidth $HeaderHeight $White
$logo                = New-Object System.Windows.Forms.PictureBox
$logo.Location       = New-Object System.Drawing.Point(($Margin - 8), 18)
$logo.Size           = New-Object System.Drawing.Size(208, 52)
$logo.SizeMode       = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
$logo.ImageLocation  = "https://raw.githubusercontent.com/rickpro2/RMPIT-TechToolkit/main/logo.png"
$HeaderTextX         = $Margin + $CardWidth + $Margin
$HeaderTitle         = New-UILabel "Tech Toolkit" $HeaderTextX 16 400 32 (New-UIFont 24 "Bold") $TextDark "MiddleLeft"
$HeaderSubtitle      = New-UILabel "Windows 11 Debloat && System Helper" $HeaderTextX 48 400 22 (New-UIFont 14) $TextMuted "MiddleLeft"
$AdvancedLabel       = New-UILabel "Advanced users only" ($FormWidth - $Margin - 200) 18 200 52 (New-UIFont 14 "Bold") $Red "MiddleRight"
$HeaderLine          = New-UIPanel 0 ($HeaderHeight - 3) $FormWidth 3 $Orange
$Header.Controls.AddRange(@($logo, $HeaderTitle, $HeaderSubtitle, $AdvancedLabel, $HeaderLine))
$RMPITTechToolkit.Controls.Add($Header)

# Section cards
$ToolTip     = New-Object System.Windows.Forms.ToolTip
$ToolTip.InitialDelay = 200
$ToolTip.ReshowDelay  = 100
$ToolTip.AutoPopDelay = 20000
$TitleFont   = New-UIFont 18 "Bold"
$ButtonFont  = New-UIFont 14
$ButtonWidth = $CardWidth - (2 * $CardPadding)
$CardX       = $Margin

foreach ($Section in $Sections) {

    $Card = New-UIPanel $CardX ($HeaderHeight + $Margin) $CardWidth $CardHeight $White
    $Card.Controls.Add((New-UIPanel 0 0 $CardWidth 4 $Blue))
    $Card.Controls.Add((New-UILabel $Section.Title ($CardPadding - 3) 14 $ButtonWidth 32 $TitleFont $TextDark "MiddleLeft"))

    $ButtonY = $TitleHeight
    foreach ($Item in $Section.Buttons) {
        $Button           = New-Object System.Windows.Forms.Button
        $Button.Text      = $Item.Text
        $Button.Location  = New-Object System.Drawing.Point($CardPadding, $ButtonY)
        $Button.Size      = New-Object System.Drawing.Size($ButtonWidth, $ButtonHeight)
        $Button.Font      = $ButtonFont
        $Button.BackColor = $Blue
        $Button.ForeColor = $White
        $Button.FlatStyle = "Flat"
        $Button.Cursor    = [System.Windows.Forms.Cursors]::Hand
        $Button.FlatAppearance.BorderSize         = 0
        $Button.FlatAppearance.MouseOverBackColor = $BlueHover
        $Button.FlatAppearance.MouseDownBackColor = $BlueDown
        $Button.Add_Click($Item.Click)
        $ToolTip.SetToolTip($Button, $Item.Tip)
        $Card.Controls.Add($Button)
        $ButtonY += $ButtonHeight + $ButtonGap
    }

    $RMPITTechToolkit.Controls.Add($Card)
    $CardX += $CardWidth + $Margin
}

# Footer
$VersionText = "RMPIT LLC  |  v$ToolkitVersion"
if ($ToolkitBranch -ne "main") { $VersionText = "TEST MODE: $ToolkitBranch  |  v$ToolkitVersion" }
$Footer = New-UILabel $VersionText $Margin ($FormHeight - $FooterHeight) ($FormWidth - (2 * $Margin)) $FooterHeight (New-UIFont 12) $TextMuted "MiddleRight"
$RMPITTechToolkit.Controls.Add($Footer)

# Start with no button selected, so Enter does not run one by accident
$RMPITTechToolkit.ActiveControl = $Footer

[void]$RMPITTechToolkit.ShowDialog()
