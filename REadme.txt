========================================================================
GODLU EYE COMFORT
A lightweight Windows display, browser zoom, and eye-comfort utility
========================================================================

OVERVIEW
--------
Godlu Eye Comfort helps reduce eye strain during extended desktop and
reading sessions by automating monitor hardware brightness, contrast,
Windows DPI scaling, browser/web layout zoom, and eye-comfort prompts
in one simple utility.

SYSTEM REQUIREMENTS
-------------------
- Operating System: Windows 10 or Windows 11 (single-display setup)
- Shell: Windows PowerShell (built into Windows 10 and Windows 11)
- Display Hardware:
  * Desktop PC with an external monitor (DDC/CI enabled) or a laptop
    connected to a single external monitor: Full support for brightness,
    contrast, Windows DPI scaling, and browser zoom.
  * Laptop built-in screen only: Windows DPI scaling and browser zoom
    work normally, while hardware contrast adjustment is not supported
    by internal laptop panels.

INCLUDED FILES
--------------
- Godlu Eye Comfort script (.ps1)
- Configuration file (.json)
- Custom desktop icon (.ico)
- ControlMyMonitor.exe (unmodified helper utility)
- SetDpi.exe (unmodified helper utility)
- README.txt (this instruction guide)

HOW TO USE
----------
1. EXTRACT THE FOLDER
   Extract all files from the ZIP archive into a permanent folder on
   your PC (for example, C:\Godlu). Do not run the script directly from
   inside the zipped folder.

2. ONE-TIME POWERSHELL UNLOCK
   Windows blocks local PowerShell scripts by default. You only need to
   unlock this once on your PC:
   - Press the Windows key, type PowerShell, and press Enter.
   - Paste the command below into PowerShell and press Enter:

     Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

   - If prompted to confirm, type Y and press Enter.

3. LAUNCH GODLU
   In that same PowerShell window:
   - Type & followed by a space (like this: & )
   - Drag and drop the .ps1 script file from your extracted folder
     straight into the PowerShell window.
   - Press Enter.

4. DESKTOP SHORTCUT
   Once launched, Godlu automatically creates its desktop shortcut with
   the custom icon so you can launch it directly from your desktop
   anytime afterward.

GRATITUDE, CREDITS & THIRD-PARTY LICENSES
-----------------------------------------
Godlu Eye Comfort is an independent automation script that relies on two
generous freeware/open-source command-line utilities to communicate with
Windows display settings.

Sincere thanks and full credit go to their original creators. Both
executables are included completely unmodified, and all copyright,
ownership, and licensing rights to those tools belong exclusively to
their respective authors:

1. ControlMyMonitor.exe
   - Created by: Nir Sofer (NirSoft)
   - Official Website: https://www.nirsoft.net/utils/control_my_monitor.html
   - Ownership & License: All rights and copyright belong exclusively to
     Nir Sofer / NirSoft. Bundled unmodified in accordance with NirSoft's
     freeware distribution terms. Thank you to NirSoft for making this
     invaluable utility freely available to the community.

2. SetDpi.exe
   - Created by: Nikolaos Georgiou (imniko)
   - Official Website: https://github.com/imniko/SetDPI
   - Ownership & License: All rights and copyright belong exclusively to
     Nikolaos Georgiou. Distributed unmodified under the terms of the
     MIT License. Thank you to imniko for sharing this tool openly.

DISCLAIMER
----------
Godlu Eye Comfort is shared freely in the spirit of helping fellow
computer users protect their eyes. Provided as-is for personal comfort
and convenience. Always keep all bundled files together in the same
folder so the script can locate its helper utilities and icon properly.