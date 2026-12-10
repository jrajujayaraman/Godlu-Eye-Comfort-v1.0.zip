# GODLU EYE COMFORT
**A lightweight Windows display, browser zoom, and eye-comfort utility**

## Overview
Godlu Eye Comfort helps reduce eye strain during extended desktop and reading sessions by automating monitor hardware brightness, contrast, Windows DPI scaling, browser/web layout zoom, and eye-comfort prompts in one simple utility.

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
