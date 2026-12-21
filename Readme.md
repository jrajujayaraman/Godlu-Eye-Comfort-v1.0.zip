# GODLU EYE COMFORT
**A lightweight Windows display, browser zoom, and eye-comfort utility**

## Overview
Godlu Eye Comfort helps reduce eye strain during extended desktop and reading sessions by automating monitor hardware brightness, contrast, Windows DPI scaling, browser/web layout zoom, and eye-comfort prompts in one simple utility.

## Acknowledgments
* Thanks to **NirSoft** (Nir Sofer) for `ControlMyMonitor` (freeware; distributed unmodified with its original files) and to the developer of **SetDPI** (`imniko/SetDPI`, Unlicense) for making display scaling control possible.

## Why I Built Godlu Eye Comfort

> *"Comfortable screens shouldn't require complicated settings—
> especially when aging eyes or conditions like glaucoma make
> reading exhausting."* GODLU Name God Look. Vision is gods gift to mankind, look is phonetically called Luk; I took the last letter K out to get GoDlu.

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

## Download & Security Verification
Download the `.zip` package **only** from the **[Releases](../../releases)** page on the right side of this repository.

- **Official SHA-256 Checksum:** `c13444e311168cc2c3cbdba1edafd577a9628ce625763424b3c454d068238f22`
- **Verify Before Running (Optional):** Open PowerShell in the folder containing the downloaded `.zip` and run:
  ```powershell
  Get-FileHash .\Godlu-Eye-Comfort-v1.0.zip -Algorithm SHA256 | Format-List