<p align="center">
  <img src="logo.png" alt="RMPIT" width="420">
</p>

<h1 align="center">RMPIT Tech Toolkit</h1>

<p align="center">
  One window for setting up, maintaining and repairing Windows 11 PCs.<br>
  <b>Version 4.0.0</b> · <a href="CHANGELOG.md">Changelog</a>
</p>

<p align="center">
  <img src="docs/launcher.png" alt="The RMPIT Tech Toolkit window, with buttons grouped into Activation, Installers, Tools and Testing" width="820">
</p>

> [!WARNING]
> **For advanced users.** These scripts run as administrator and make real changes to the PC. Back up important files first.

## Quick start

Open **PowerShell** and run:

```powershell
irm https://raw.githubusercontent.com/rickpro2/RMPIT-TechToolkit/main/Launcher/RMPIT-Launcher.ps1 | iex
```

This opens the toolkit without installing it. Hover over a button to see what it does, then click to run it. Windows asks for permission before most scripts start.

PCs set up with [`autounattend.xml`](#automatic-windows-setup) already have an **RMPIT Tech Toolkit** shortcut on the desktop.

**You need:** Windows 11, an administrator account and an internet connection.

## What's inside

### Activation

| Button | What it does |
|---|---|
| **Activate Windows 1** | Opens the Windows activation menu, using the latest version |
| **Activate Windows 2** | Opens the same menu, using a fixed version |
| **Activate Office** | Opens the Microsoft Office activation menu |

You are responsible for having a valid license for Windows and Office.

### Installers

| Button | What it does |
|---|---|
| **Apps 1** | Full set: Chrome, VLC, 7-Zip, Notepad++, Zoom, Acrobat Reader, Office, Winget-AutoUpdate, WiGUI, Open-Shell, RustDesk, WinRAR, Telegram, Surfshark, AllDup and Rufus |
| **Apps 3** | Basic set: Chrome, WinRAR, VLC, Zoom, Acrobat Reader and Office |
| **Tor Browser** | Installs or updates Tor Browser for all users |

### Tools

| Button | What it does |
|---|---|
| **PC Info Report** | Saves the model, serial number, Windows version, activation, memory, drive health and network details to a text file |
| **Windows Repair** | Repairs damaged Windows system files with DISM and SFC. Can take 30 minutes or more |
| **Chris Titus Tool** | Opens the free [Chris Titus Windows Utility](https://github.com/ChrisTitusTech/winutil) |
| **System Maintenance** | Creates a restore point, cleans up the disk and temp files, empties the Recycle Bin and resets the network connection |
| **Time & Auto Arrange** | Shows seconds on the taskbar clock and auto arranges desktop icons |

PC Info Reports are saved in `C:\ProgramData\RMPIT\Reports`. They include serial numbers and network details, so share them with care.

### Testing

| Button | What it does |
|---|---|
| **Install / Update Tron** | Installs the newest [TronScript](https://github.com/bmrf/tron), about 430 MB |
| **Run Tron** | Runs the TronScript cleanup. **Restart the PC first.** Can take several hours |

## Updates

| What | How it stays up to date |
|---|---|
| **Toolkit** | Checks [`version.txt`](version.txt) each time it opens and switches to the newest version if there is one. The version is shown in the bottom right corner |
| **Tron and Tor Browser** | Compare the installed version with the newest official release, and only download if it's different. Downloads are checked against the official SHA-256 checksum |
| **Apps 1 and Apps 3** | Use [winget](https://learn.microsoft.com/windows/package-manager/winget/), which gets the current version of each app |

After a new version is published, GitHub can take about five minutes to start serving it.

## Automatic Windows setup

[`autounattend.xml`](autounattend.xml) answers the Windows 11 setup questions for you and prepares the PC. To use it, copy it to the top folder of a Windows 11 USB installer, then start the PC from that USB drive.

**It will:**

- Skip the TPM, Secure Boot and memory checks
- Create a local administrator account named `RMPIT` and sign in once
- Remove many built-in apps, including OneDrive, Teams, Xbox, Photos and Paint
- Install Chrome, VLC, Zoom, Acrobat Reader, AnyDesk and Office
- Add the toolkit and Chris Titus WinUtil shortcuts, plus the [Winhance](https://github.com/memstechtips/Winhance) installer, to the desktop

> [!IMPORTANT]
> - Set your own account password in the file before you use it.
> - It keeps Windows Update paused, using a daily task named `PauseWindowsUpdate`. Delete that task to get updates again.
> - It turns off automatic device encryption. Turn BitLocker on yourself if the PC needs it.

The file was made with the [Schneegans unattend generator](https://schneegans.de/windows/unattend-generator/).

## Project files

```text
RMPIT-TechToolkit
├── Launcher
│   └── RMPIT-Launcher.ps1      The toolkit window
├── Scripts
│   ├── Activation              Windows and Office activation
│   ├── Installers              Apps, Tor Browser and Tron
│   └── Tools                   Reports, repair and maintenance
├── docs                        Pictures for this page
├── autounattend.xml            Automatic Windows setup
├── version.txt                 Newest version number
├── CHANGELOG.md                What changed in each version
└── README.md
```

## Making changes

**Add a button**

1. Put the script in the right folder under `Scripts`.
2. In `Launcher/RMPIT-Launcher.ps1`, add a function that runs it, like the ones already there.
3. Add one line to `$Sections` in the same file. The layout adjusts itself.

**Test a branch before merging**

Put the branch name in the first line, then run both lines in PowerShell. Every button uses that branch, and the toolkit shows **TEST MODE** at the bottom. Close PowerShell to go back to normal.

```powershell
$env:RMPIT_BRANCH = "your-branch-name"
irm "https://raw.githubusercontent.com/rickpro2/RMPIT-TechToolkit/$env:RMPIT_BRANCH/Launcher/RMPIT-Launcher.ps1" | iex
```

**Release a new version**

1. Change the number in `version.txt`, in `$ToolkitVersion` in the launcher, and at the top of this page.
2. Add what changed to `CHANGELOG.md`.
3. Merge into `main`. Every PC gets it the next time the toolkit opens.

## Troubleshooting

| Problem | Try this |
|---|---|
| "Failed to download script" | Check the internet connection, and that a firewall isn't blocking `raw.githubusercontent.com` |
| An old version opens | Wait five minutes, then open the toolkit again |
| Tron or Tor says a file is missing | Antivirus may have removed it. Check its quarantine list |
| Windows Repair can't finish step 1 | Check the internet connection, then run it again |

---

<p align="center">Made by RMPIT LLC</p>
