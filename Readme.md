# GODLU EYE COMFORT
**A lightweight Windows display, browser zoom, and eye-comfort utility**

**Tip:** To find this page quickly on Google, search `"Godlu Eye Comfort" site:github.com`
> 
Godlu Eye Comfort helps reduce eye strain during extended desktop and reading sessions by automating monitor hardware brightness, contrast, Windows DPI scaling, browser/web layout zoom, and eye-comfort prompts in one simple utility.

## Acknowledgments
* Thanks to **NirSoft** (Nir Sofer) for `ControlMyMonitor` (freeware; distributed unmodified with its original files) and to the developer of **SetDPI** (`imniko/SetDPI`, Unlicense) for making display scaling control possible.

## Why I Built Godlu Eye Comfort

> *"Comfortable screens shouldn't require complicated settings—especially when aging eyes or conditions like glaucoma make reading exhausting."*

**Why the name "Godlu"?** It comes from *God Look*—vision is God's gift to mankind. *Look* is phonetically *Luk*, and removing the final *K* gives **Godlu**.

**Godlu Eye Comfort** was created with a simple, heartfelt objective
to share a free, one-click Windows display helper for older adults,
readers managing eye conditions such as glaucoma, and anyone tired
of harsh, glaring screens.

Originally inspired by insight from the **FitEyes** community,
this pack brings together the essential visual adjustments that
matter most for strained eyes:

- ✅ **Balanced Contrast & Softer Brightness First:** Tames harsh screen glare before eye fatigue sets in.
- ✅ **Instant Large, Readable Text:** Scales Windows DPI and browser layouts so words stay clear without squinting.
- ✅ **Quick Area Zoom Toggle (Ctrl + Alt + Z):** Press once to magnify tiny print (like N8 text) right where you are looking, and press again to zoom back out and close it—without changing your whole screen layout.
- ✅ **Browser Layout Scale Dropdown:** Pick your preferred webpage scale from the dropdown (notes included right inside the window).
- ✅ **Gentle Distant-View & Blink Reminders (Zina):** Prompts you at regular intervals to look away into the distance and restore a healthy blinking rate.

## Why Contrast First, Then Brightness?

Most people turn down screen brightness first when their eyes feel tired—
but lowering brightness alone dims both the background and the text,
leaving faint grey letters that make aging or sensitive eyes strain harder.

**Godlu Eye Comfort** follows a two-step visual order instead:

1. **Set Contrast First (Text Clarity):** Defines a clean, sharp separation
   between dark letters and the white background so every word stays crisp.
2. **Adjust Brightness Second (Glare Comfort):** Softens the overall screen
   backlight to a gentle, comfortable glow without washing out the letters.

With our sliders and one-click preset, you can lock in crisp contrast first
and fine-tune brightness to whatever feels most restful for your eyes.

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
* `ControlMyMonitor.exe` (unmodified NirSoft freeware utility; keep with original package files if redistributing)
* `SetDpi.exe` (unmodified helper utility)
* `README.txt` (instruction guide)

## Screenshots

### Settings Input Box
![Settings input box](settings-box.png)

### In-Page Zoom View
![In-page zoom view](zoom-demo.png)

### Zina Distant-View & Blink Reminder
![Zina Eye Blink and Distant View Alert](zina-blink-alert.png)

Calibration Panel showing the new **Reset Windows / Browser Defaults** button in v3.0:

![Godlu Eye Comfort v3.0 Reset Button](reset-button.png)

## Download & Security Verification
Download the `.zip` package **only** from the **[Releases](../../releases)** page on the right side of this repository.

- **Official SHA-256 Checksum:** `c13444e311168cc2c3cbdba1edafd577a9628ce625763424b3c454d068238f22`
- **Verify Before Running (Optional):** Open PowerShell in the folder containing the downloaded `.zip` and run:
  ```powershell
  Get-FileHash .\Godlu-Eye-Comfort-v1.0.zip -Algorithm SHA256 | Format-List
  ```

  ## Security & Authenticity Notice

* **Official Source Only:** Only download **Godlu Eye Comfort** directly from this official GitHub repository. Do not trust modified copies shared on third-party sites.
* **Third-Party Tool Terms:** `ControlMyMonitor.exe` is NirSoft freeware and must be redistributed unmodified with its original files; `SetDpi.exe` is included unmodified as a helper utility.
* **Verify Before Running:** Check the **SHA-256 hash** of your downloaded file against the official hash listed above. If the hash does not match, do not run the file.
* **No Liability for Modified Copies:** The author is only responsible for the unmodified files published in this repository and is not liable for third-party alterations.

## How to Use

### 1. Extract the Folder
Extract all files from the ZIP archive into a permanent folder on your PC (for example, `C:\Godlu`). Do not run the script directly from inside the zipped folder.

### 2. One-Time PowerShell Unlock
Windows blocks local PowerShell scripts by default. You only need to unlock this once on your PC:
1. Press the **Windows key**, type `PowerShell`, and press **Enter**.
2. Paste this command into PowerShell and press **Enter**: `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`

## Important Instructions: Windows 10 & Windows 11 First-Run Notes

>  [!NOTE]
> **Windows 10 & Windows 11 Upgraded PCs (SAC Off):** `Godlu-Eye-Comfort.exe` and its bundled helper utilities (`SetDpi.exe` and `ControlMyMonitor.exe`) may trigger a **Windows Defender / SmartScreen** prompt on first run. On **Windows 10**—and on **Windows 11 PCs upgraded from Windows 10** (where Smart App Control is typically **Off** by default)—simply click **More info → Run anyway** (or run the `.ps1` script instead, and verify the **SHA-256 checksum** if you wish). Each file keeps its own terms: `ControlMyMonitor.exe` is NirSoft freeware (redistributed unmodified with its original documentation), and `SetDpi.exe` is an unmodified helper utility from `imniko/SetDPI` 

> [!TIP]
> **Windows 11 Fresh Installs (Smart App Control On):** On clean Windows 11 installs where **Smart App Control (SAC)** is **On**, Windows will generally block unsigned `.exe` files. Although recent Windows 11 updates let you toggle SAC **On/Off** in Windows Security, **you do not need to disable it**—simply leave SAC on and run **`Godlu Eye comfort MODIFIED .PS1`** in PowerShell instead.
1. **Allow Local Scripts (One-Time Setup):** Open Windows PowerShell (`Win + R` → type `powershell` → press `Enter`) and run:
   `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`
   (This applies only to your current user account, not system-wide.)
   - *Alternative if Right-Click Fails or Closes Quickly:* Open Windows PowerShell, type `powershell -ExecutionPolicy Bypass -File ` (with a trailing space), drag and drop `Godlu Eye comfort MODIFIED .PS1` (not just a folder) into the window, and press `Enter`.
   - If the path contains spaces and did not auto-quote, wrap the path in double quotes (for example: `powershell -ExecutionPolicy Bypass -File "C:\Path\To\Godlu Eye comfort MODIFIED .PS1"`).
2. **Find the Yellow Tray Icon (`^`):** On Windows 10 and Windows 11, new system tray icons may be hidden in the overflow area by default. Click the **Show hidden icons (`^`)** up-arrow near the bottom-right clock on your taskbar to find the yellow Godlu Eye Comfort icon (you can drag it onto the main taskbar so it stays visible).

## Code signing policy

## Security & Code Signing Transparency

**Godlu Eye Comfort** is an independent, free, open-source project released under the MIT License. 

* **Unsigned Binaries:** The bundled executables/scripts are currently **unsigned** (not code-signed with a commercial certificate). Because of this, Windows SmartScreen or Windows Security may display an *"Unknown publisher"* warning when you first run the utility.
* **Open for Inspection:** All original `.bat`, `.vbs`, `.ahk`, and PowerShell scripts are plain text and fully open in this repository so anyone can inspect, audit, or modify them before running.
* **Built-in Voice Reminders:** Eye-break voice alerts use the standard, built-in Windows **Microsoft Zira** text-to-speech voice—no external audio downloads or background internet access required.
* **Third-Party Helper Tools:** Multi-PC display adjustments rely on lightweight, unmodified third-party utilities (such as `SetDPI.exe`).
* ## License

This project is licensed under the **MIT License** — you are free to use, modify, and share it for personal or community eye comfort. See the [LICENSE](LICENSE) file for the full text.
