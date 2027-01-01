# Changelog

What changed in each version of the RMPIT Tech Toolkit, newest first.

Version numbers look like **4.1.2**:

- **4**: big changes
- **1**: new tools or features
- **2**: small fixes

## 4.0.0 (2026-12-31)

### Added

- **PC Info Report:** saves the PC's hardware, Windows, activation, drive and network details to a text file.
- **Windows Repair:** repairs Windows system files with DISM and SFC.
- Descriptions when you hover over a button.
- A version number, `version.txt` and an update check when the toolkit opens.
- A test mode for trying a branch before it goes live.
- This changelog.

### Changed

- New look: matching cards, aligned buttons and RMPIT colors.
- **Tron** now comes from its official site instead of rickieproctor.com. It always gets the newest release, checks the download, and skips it if you already have that version.
- **Tor Browser** now comes from the Tor Project, with the same checks. Each user's data is kept in their own profile.
- **Run Tron** reminds you to restart the PC first.
- **Windows setup file:** Winhance comes from its official GitHub page, and the WinUtil download is now a shortcut to the free version.
- Rewrote the README to match what the toolkit does.

### Fixed

- Tron failed to install because the certificate on the old download site had expired.
- The Tron installer could pick the wrong folder after unpacking.
- The Tor Browser desktop shortcut pointed to a file that doesn't exist.
- The toolkit window didn't show the RMPIT icon.

### Removed

- The **Install Printer** button and script.

## 3.4 and earlier (March to August 2026)

These versions didn't have a changelog. Highlights from the project history:

- **April 2026:** added the printer script, moved the Tor Browser installer into Installers, and updated the app lists.
- **March 2026:** first version, with the launcher, activation scripts, app installers, Windows setup file, Time & Auto Arrange and Tron.

See the [full commit history](https://github.com/rickpro2/RMPIT-TechToolkit/commits/main) for details.
