# GODLU EYE COMFORT
**A lightweight Windows display, browser zoom, and eye-comfort utility**

## Overview
Godlu Eye Comfort helps reduce eye strain during extended desktop and reading sessions by automating monitor hardware brightness, contrast, Windows DPI scaling, browser/web layout zoom, and eye-comfort prompts in one simple utility.
## Acknowledgments
* Thanks to **NirSoft** for their command-line monitor utilities and to the developer of **SetDPI** for making display scaling control possible.
## Key Features
* **Eye Comfort & Display Tuning:** Adjusts screen comfort settings such as brightness, contrast, and display scaling for less eye strain.
* **Page Zoom / Layout Scaling:** Enlarges page layout scaling so text and elements are easier to read comfortably without squinting.
* **Background Tray Control:** Runs quietly in the system tray for quick access without cluttering your screen.

## System Requirements
* **Operating System:** Windows 10 or Windows 11 (single-display setup)
* **Shell:** Windows PowerShell (built into Windows 10 and Windows 11)
* **Display Hardware:**
  * **Desktop PC with an external monitor (DDC/CI enabled) or a laptop connected to a single external monitor:** Full support for brightness, contrast, Windows DPI scaling, and browser zoom.
  * **Laptop built-in screen only:** Windows DPI scaling and browser zoom work normally, while hardware contrast adjustment is not supported by internal laptop panels.

## Included Files
* Godlu Eye Comfort script (`.ps1`)
* Configuration file (`.json`)
* Custom desktop icon (`.ico`)
* `ControlMyMonitor.exe` (unmodified helper utility)
* `SetDpi.exe` (unmodified helper utility)
* `README.txt` (instruction guide)

## How to Use

### 1. Extract the Folder
Extract all files from the ZIP archive into a permanent folder on your PC (for example, `C:\Godlu`). Do not run the script directly from inside the zipped folder.

### 2. One-Time PowerShell Unlock
Windows blocks local PowerShell scripts by default. You only need to unlock this once on your PC:
1. Press the **Windows key**, type `PowerShell`, and press **Enter**.
2. Paste the command below into PowerShell and press **Enter**:
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   https://github.com/jrajujayaraman/Godlu-Eye-Comfort-v1.0.zip
   https://github.com/jrajujayaraman/Godlu-Eye-Comfort-v1.0.zip
   ### Important Windows 11 First-Run Notes
   
   **Unblock the Downloaded Files:** Before running, right-click the `.ps1` file (and the `.exe` helpers if needed) → **Properties** → check **Unblock** at the bottom → click **OK**. (Windows 11 Smart App Control or Defender may warn on unsigned community scripts.)
Important INstructions:
### Important Windows 11 First-Run Notes
1. **Unblock the Downloaded Files:** Before running, right-click the `.ps1` file (and the `.exe` helpers if needed) → **Properties** → check **Unblock** at the bottom → click **OK**. (Windows 11 Smart App Control or Defender may warn on unsigned community scripts.)
2. **Find the Yellow Tray Icon (`^`):** On Windows 11, new system tray icons are hidden by default. Click the **Show hidden icons (`^`)** up-arrow near the bottom-right clock on your taskbar to find the **yellow Godlu Eye Comfort icon** (you can drag it onto the main taskbar so it stays visible).
