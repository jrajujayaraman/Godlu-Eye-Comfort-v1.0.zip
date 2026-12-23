# ==============================================================================
# 1. TRUE PORTABLE PATH & EXECUTABLE RESOLUTION (.PS1 & .EXE SAFE)
# ==============================================================================
param(
    [switch]$BackgroundRun
)

$currentProcPath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
$isCompiledExe   = ($currentProcPath -notlike "*powershell.exe" -and $currentProcPath -notlike "*pwsh.exe")

$scriptPath = if ($isCompiledExe) {
    $currentProcPath
} elseif ($PSCommandPath) {
    $PSCommandPath
} else {
    $MyInvocation.MyCommand.Path
}

$appDir = if ($isCompiledExe) {
    [System.IO.Path]::GetDirectoryName($currentProcPath).TrimEnd('\')
} elseif ($scriptPath) {
    Split-Path -Parent $scriptPath
} elseif ($PSScriptRoot) {
    $PSScriptRoot
} else {
    [System.AppDomain]::CurrentDomain.BaseDirectory.TrimEnd('\')
}

# Only self-detach if running as a raw .ps1 script (PS2EXE -noConsole handles .exe)
if (-not $isCompiledExe -and -not $BackgroundRun -and $scriptPath) {
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath`" -BackgroundRun" -WindowStyle Hidden
    exit
}

# Give Windows logon, secondary drives (like E:), and Explorer tray time to settle
if ($BackgroundRun) {
    Start-Sleep -Seconds 3
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Speech
[System.Windows.Forms.Application]::EnableVisualStyles()

function Show-HighContrastConfirm {
    param(
        [string]$Title = "Confirm Reset",
        [string]$Message
    )

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $Title
    $dlg.Size = New-Object System.Drawing.Size(500, 230)
    $dlg.StartPosition = "CenterScreen"
    $dlg.BackColor = [System.Drawing.Color]::Black
    $dlg.ForeColor = [System.Drawing.Color]::Yellow
    $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox = $false
    $dlg.MinimizeBox = $false
    $dlg.TopMost = $true

    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $Message
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
    $lbl.ForeColor = [System.Drawing.Color]::Yellow
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.Size = New-Object System.Drawing.Size(445, 100)
    $dlg.Controls.Add($lbl)

    $btnYes = New-Object System.Windows.Forms.Button
    $btnYes.Text = "Yes"
    $btnYes.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $btnYes.BackColor = [System.Drawing.Color]::DarkGreen
    $btnYes.ForeColor = [System.Drawing.Color]::White
    $btnYes.FlatStyle = "Flat"
    $btnYes.Size = New-Object System.Drawing.Size(110, 40)
    $btnYes.Location = New-Object System.Drawing.Point(130, 130)
    $btnYes.DialogResult = [System.Windows.Forms.DialogResult]::Yes
    $dlg.Controls.Add($btnYes)

    $btnNo = New-Object System.Windows.Forms.Button
    $btnNo.Text = "No"
    $btnNo.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $btnNo.BackColor = [System.Drawing.Color]::DarkRed
    $btnNo.ForeColor = [System.Drawing.Color]::White
    $btnNo.FlatStyle = "Flat"
    $btnNo.Size = New-Object System.Drawing.Size(110, 40)
    $btnNo.Location = New-Object System.Drawing.Point(260, 130)
    $btnNo.DialogResult = [System.Windows.Forms.DialogResult]::No
    $dlg.Controls.Add($btnNo)

    $dlg.AcceptButton = $btnYes
    $dlg.CancelButton = $btnNo

    try {
        return $dlg.ShowDialog()
    } finally {
        $dlg.Dispose()
    }
}

function Show-HighContrastInfo {
    param(
        [string]$Title = "Reset Complete",
        [string]$Message
    )

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = $Title
    $dlg.Size = New-Object System.Drawing.Size(500, 215)
    $dlg.StartPosition = "CenterScreen"
    $dlg.BackColor = [System.Drawing.Color]::Black
    $dlg.ForeColor = [System.Drawing.Color]::Yellow
    $dlg.FormBorderStyle = "FixedDialog"
    $dlg.MaximizeBox = $false
    $dlg.MinimizeBox = $false
    $dlg.TopMost = $true

    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $Message
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
    $lbl.ForeColor = [System.Drawing.Color]::Yellow
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.Size = New-Object System.Drawing.Size(445, 95)
    $dlg.Controls.Add($lbl)

    $btnOk = New-Object System.Windows.Forms.Button
    $btnOk.Text = "OK"
    $btnOk.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $btnOk.BackColor = [System.Drawing.Color]::DarkGreen
    $btnOk.ForeColor = [System.Drawing.Color]::White
    $btnOk.FlatStyle = "Flat"
    $btnOk.Size = New-Object System.Drawing.Size(120, 40)
    $btnOk.Location = New-Object System.Drawing.Point(185, 125)
    $btnOk.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $dlg.Controls.Add($btnOk)

    $dlg.AcceptButton = $btnOk

    try {
        [void]$dlg.ShowDialog()
    } finally {
        $dlg.Dispose()
    }
}

# ==============================================================================
# 2. BULLETPROOF SINGLE-INSTANCE GUARD (PREVENTS GHOST TRAY ICONS)
# ==============================================================================
$mutexName = "Global\GodluEyePracComfort_SingleInstanceLock"
$isNewInstance = $false
$global:mutex = New-Object System.Threading.Mutex($true, $mutexName, [ref]$isNewInstance)

if (-not $isNewInstance) {
    exit
}

# ==============================================================================
# 3. SAFE GLOBAL HOTKEY (CTRL + ALT + Z) USING REGISTERHOTKEY
# ==============================================================================
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public class SafeHotkey {
    [DllImport("user32.dll")]
    public static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);

    [DllImport("user32.dll")]
    public static extern bool UnregisterHotKey(IntPtr hWnd, int id);
}
"@

# ==============================================================================
# 4. ICON RESOLUTION & FALLBACK GENERATOR
# ==============================================================================
$iconPath = Join-Path $appDir "eye_comfort.ico"

if (-not (Test-Path $iconPath)) {
    try {
        $bmp = New-Object System.Drawing.Bitmap(64, 64)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.SmoothingMode = 'AntiAlias'
        $g.Clear([System.Drawing.Color]::Transparent)
        $yellow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 215, 0))
        $border = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(255, 40, 40, 40), 3)
        $g.FillEllipse($yellow, 3, 3, 58, 58)
        $g.DrawEllipse($border, 3, 3, 58, 58)
        $font = New-Object System.Drawing.Font('Segoe UI', 16, [System.Drawing.FontStyle]::Bold)
        $black = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black)
        $sf = New-Object System.Drawing.StringFormat
        $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
        $g.DrawString('EYE', $font, $black, (New-Object System.Drawing.RectangleF(0, 2, 64, 64)), $sf)

        $fs = [System.IO.File]::Create($iconPath)
        $bw = New-Object System.IO.BinaryWriter($fs)
        $ms = New-Object System.IO.MemoryStream
        $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
        $pngBytes = $ms.ToArray()
        $bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]1)
        $bw.Write([byte]64); $bw.Write([byte]64); $bw.Write([byte]0); $bw.Write([byte]0)
        $bw.Write([uint16]1); $bw.Write([uint16]32)
        $bw.Write([uint32]$pngBytes.Length); $bw.Write([uint32]22)
        $bw.Write($pngBytes)
        $bw.Close(); $fs.Close(); $ms.Close(); $g.Dispose(); $bmp.Dispose()
    } catch {}
}

$customIcon = if (Test-Path $iconPath) { New-Object System.Drawing.Icon($iconPath) } else { [System.Drawing.SystemIcons]::Application }

# ==============================================================================
# 5. LOAD PRESETS & PAST CONFIGURATION PARAMETERS (PORTABLE)
# ==============================================================================
$presetFile   = Join-Path $appDir "presets.json"
$baselineFile = Join-Path $appDir "baseline.json"

$defaultData = @{
    LastActive = "godlu"
    Profiles   = @{
        "godlu" = @{
            Contrast     = 58
            Brightness   = 39
            FF           = "1.16"
            Chrome       = "1.00"
            Edge         = "1.00"
            DPI          = "125"
            BreakMins    = 20
            BreakSeconds = 20
        }
    }
}

$lastActive = "godlu"
$presets = $defaultData.Profiles

if (Test-Path $presetFile) {
    try {
        $jsonRaw = Get-Content $presetFile -Raw | ConvertFrom-Json
        if ($jsonRaw.LastActive) { $lastActive = [string]$jsonRaw.LastActive }

        $sourceProfiles = if ($jsonRaw.Profiles) { $jsonRaw.Profiles } else { $jsonRaw }
        $loaded = @{}
        foreach ($prop in $sourceProfiles.PSObject.Properties) {
            if ($prop.Name -eq "LastActive") { continue }
            $val = $prop.Value
            $c = if ($null -ne $val.Contrast -and [int]$val.Contrast -gt 0) { [int]$val.Contrast } else { 58 }
            $b = if ($null -ne $val.Brightness) { [int]$val.Brightness } else { 39 }

            $loaded[$prop.Name] = @{
                Contrast     = $c
                Brightness   = $b
                FF           = if ($val.FF) { [string]$val.FF } else { "1.16" }
                Chrome       = if ($val.Chrome) { [string]$val.Chrome } else { "1.00" }
                Edge         = if ($val.Edge) { [string]$val.Edge } else { "1.00" }
                DPI          = if ($val.DPI) { [string]$val.DPI } else { "125" }
                BreakMins    = if ($null -ne $val.BreakMins) { [int]$val.BreakMins } else { 20 }
                BreakSeconds = if ($null -ne $val.BreakSeconds) { [int]$val.BreakSeconds } else { 20 }
            }
        }
        if ($loaded.Count -gt 0) { $presets = $loaded }
        if (-not $presets.ContainsKey($lastActive)) {
            $lastActive = ($presets.Keys | Select-Object -First 1)
        }
    } catch {
        $presets = $defaultData.Profiles
        $lastActive = "godlu"
    }
} else {
    [void]($defaultData | ConvertTo-Json -Depth 4 | Set-Content $presetFile -Encoding UTF8)
}

# ==============================================================================
# 6. SMART HARDWARE CONTROL FUNCTIONS (ALL CONNECTED MONITORS)
# ==============================================================================
function Get-ConnectedMonitors {
    $cmPath = Join-Path $appDir "ControlMyMonitor.exe"
    $monitors = @()
    if (-not (Test-Path $cmPath)) { return $monitors }

    $tempFile = Join-Path $env:TEMP "godlu_eye_comfort_monitors.txt"
    try {
        $p = Start-Process -FilePath $cmPath -ArgumentList "/smonitors `"$tempFile`"" -PassThru -WindowStyle Hidden
        [void]$p.WaitForExit(2000)

        if (Test-Path $tempFile) {
            $monitors = @(
                Get-Content $tempFile -ErrorAction SilentlyContinue |
                Where-Object { $_ -match '^Monitor Device Name:\s*"(.+)"' } |
                ForEach-Object { $matches[1] }
            )
            Remove-Item $tempFile -Force -ErrorAction SilentlyContinue
        }
    } catch {}

    return $monitors
}

function Set-DisplayBrightness($val) {
    $cmPath = Join-Path $appDir "ControlMyMonitor.exe"
    $success = $false

    if (Test-Path $cmPath) {
        $monitors = Get-ConnectedMonitors
        if ($monitors.Count -gt 0) {
            foreach ($mon in $monitors) {
                try {
                    $p = Start-Process -FilePath $cmPath -ArgumentList "/SetValue `"$mon`" 10 $val" -PassThru -WindowStyle Hidden -ErrorAction SilentlyContinue
                    [void]$p.WaitForExit(1000)
                    if ($p.ExitCode -eq 0) { $success = $true }
                } catch {}
            }
        } else {
            try {
                $p = Start-Process -FilePath $cmPath -ArgumentList "/SetValue Primary 10 $val" -PassThru -WindowStyle Hidden -ErrorAction SilentlyContinue
                [void]$p.WaitForExit(1000)
                if ($p.ExitCode -eq 0) { $success = $true }
            } catch {}
        }
    }

    if (-not $success) {
        try {
            $brightnessMethods = Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorBrightnessMethods -ErrorAction SilentlyContinue
            if ($brightnessMethods) {
                foreach ($method in $brightnessMethods) {
                    [void](Invoke-CimMethod -InputObject $method -MethodName WmiSetBrightness -Arguments @{ Timeout = 1; Brightness = [byte]$val } -ErrorAction SilentlyContinue)
                }
            }
        } catch {}
    }
}

function Set-DisplayContrast($val) {
    $cmPath = Join-Path $appDir "ControlMyMonitor.exe"
    if (-not (Test-Path $cmPath)) { return }

    $monitors = Get-ConnectedMonitors
    if ($monitors.Count -gt 0) {
        foreach ($mon in $monitors) {
            try {
                $p = Start-Process -FilePath $cmPath -ArgumentList "/SetValue `"$mon`" 12 $val" -PassThru -WindowStyle Hidden -ErrorAction SilentlyContinue
                [void]$p.WaitForExit(1000)
            } catch {}
        }
    } else {
        try {
            $p = Start-Process -FilePath $cmPath -ArgumentList "/SetValue Primary 12 $val" -PassThru -WindowStyle Hidden -ErrorAction SilentlyContinue
            [void]$p.WaitForExit(1000)
        } catch {}
    }
}

function Save-BaselineSnapshotOnce {
    if (Test-Path $baselineFile) { return }
    try {
        $snap = @{
            CapturedAt = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
            Brightness = 50
            Contrast   = 50
            DPI        = "100"
            FF         = "1.00"
            Chrome     = "1.00"
            Edge       = "1.00"
        }
        [void]($snap | ConvertTo-Json -Depth 2 | Set-Content $baselineFile -Encoding UTF8)
    } catch {}
}

# ==============================================================================
# 7. MAIN FORM GUI LAYOUT & STYLING
# ==============================================================================
$form = New-Object System.Windows.Forms.Form
$form.Text = "Godlu Eye Comfort v3.0 - Display & Eye-Care Calibration Tool"
$form.Size = New-Object System.Drawing.Size(520, 785)
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle
$form.MaximizeBox = $false
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.BackColor = [System.Drawing.Color]::Black
$form.ForeColor = [System.Drawing.Color]::Yellow
$form.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Regular)
$form.Icon = $customIcon

$form.Add_Paint({
    param($sender, $e)
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Yellow, 2)
    $e.Graphics.DrawRectangle($pen, 4, 4, $form.ClientSize.Width - 8, $form.ClientSize.Height - 8)
    $pen.Dispose()
})

function New-YellowBox($x, $y, $w, $h) {
    $pnl = New-Object System.Windows.Forms.Panel
    $pnl.Location = New-Object System.Drawing.Point($x, $y)
    $pnl.Size = New-Object System.Drawing.Size($w, $h)
    $pnl.BackColor = [System.Drawing.Color]::Black
    $pnl.Add_Paint({
        param($sender, $e)
        $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::Yellow, 1)
        $e.Graphics.DrawRectangle($pen, 0, 0, $sender.Width - 1, $sender.Height - 1)
        $pen.Dispose()
    })
    return $pnl
}

function New-YellowComboBox($x, $y, $w, $items, $defaultText) {
    $cmb = New-Object System.Windows.Forms.ComboBox
    $cmb.Location = New-Object System.Drawing.Point($x, $y)
    $cmb.Size = New-Object System.Drawing.Size($w, 30)
    $cmb.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $cmb.DrawMode = [System.Windows.Forms.DrawMode]::OwnerDrawFixed
    $cmb.ItemHeight = 26
    $cmb.BackColor = [System.Drawing.Color]::Black
    $cmb.ForeColor = [System.Drawing.Color]::Yellow
    $cmb.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $cmb.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)

    foreach ($item in $items) { [void]$cmb.Items.Add($item) }
    if ($cmb.Items.Contains($defaultText)) {
        $cmb.SelectedItem = $defaultText
    } else {
        $cmb.SelectedIndex = 0
    }

    $cmb.Add_DrawItem({
        param($sender, $e)
        if ($e.Index -lt 0) { return }
        $isSelected = ($e.State -band [System.Windows.Forms.DrawItemState]::Selected) -eq [System.Windows.Forms.DrawItemState]::Selected
        $bgBrush = if ($isSelected) { New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(60, 60, 0)) } else { New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black) }
        $fgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Yellow)
        $e.Graphics.FillRectangle($bgBrush, $e.Bounds)
        $text = $sender.Items[$e.Index].ToString()
        $e.Graphics.DrawString($text, $sender.Font, $fgBrush, $e.Bounds.X + 6, $e.Bounds.Y + 2)
        $bgBrush.Dispose()
        $fgBrush.Dispose()
    })
    return $cmb
}

# ==============================================================================
# 8. SECTIONS: PROFILE, CONTRAST, BRIGHTNESS, BROWSER, TIMERS
# ==============================================================================
$pnlProfileBox = New-YellowBox 16 16 472 62
$form.Controls.Add($pnlProfileBox)

$lblProfileTitle = New-Object System.Windows.Forms.Label
$lblProfileTitle.Text = "PROFILE NAME (Max 6 letters):"
$lblProfileTitle.Location = New-Object System.Drawing.Point(12, 18)
$lblProfileTitle.AutoSize = $true
$lblProfileTitle.ForeColor = [System.Drawing.Color]::Yellow
$lblProfileTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlProfileBox.Controls.Add($lblProfileTitle)

$cmbProfile = New-Object System.Windows.Forms.ComboBox
$cmbProfile.Location = New-Object System.Drawing.Point(265, 14)
$cmbProfile.Size = New-Object System.Drawing.Size(190, 30)
$cmbProfile.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDown
$cmbProfile.MaxLength = 6
$cmbProfile.BackColor = [System.Drawing.Color]::Black
$cmbProfile.ForeColor = [System.Drawing.Color]::Yellow
$cmbProfile.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$cmbProfile.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
foreach ($key in $presets.Keys) { [void]$cmbProfile.Items.Add($key) }
$pnlProfileBox.Controls.Add($cmbProfile)

$cmbProfile.Add_KeyPress({
    param($sender, $e)
    if (-not [char]::IsControl($e.KeyChar) -and -not ($e.KeyChar -match '[a-zA-Z]')) {
        $e.Handled = $true
    }
})

# CONTRAST SECTION
$pnlContrastBox = New-YellowBox 16 86 472 162
$form.Controls.Add($pnlContrastBox)

$lblContrastTitle = New-Object System.Windows.Forms.Label
$lblContrastTitle.Text = "1. CONTRAST (Keep shirt folds & buttons distinct)"
$lblContrastTitle.Location = New-Object System.Drawing.Point(12, 8)
$lblContrastTitle.AutoSize = $true
$lblContrastTitle.ForeColor = [System.Drawing.Color]::Yellow
$lblContrastTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlContrastBox.Controls.Add($lblContrastTitle)

$pnlShirtRef = New-Object System.Windows.Forms.Panel
$pnlShirtRef.Location = New-Object System.Drawing.Point(15, 34)
$pnlShirtRef.Size = New-Object System.Drawing.Size(442, 62)
$pnlShirtRef.BackColor = [System.Drawing.Color]::White
$pnlShirtRef.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $penPlacket = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(210, 210, 210), 2)
    $penWrinkle = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(220, 220, 220), 2)
    $g.DrawLine($penPlacket, 221, 4, 221, 58)
    $g.DrawBezier($penWrinkle, 45, 14, 105, 26, 155, 11, 205, 21)
    $g.DrawBezier($penWrinkle, 240, 40, 300, 26, 360, 46, 410, 32)
    $g.DrawBezier($penWrinkle, 60, 46, 120, 36, 170, 50, 208, 43)
    $brushBtn = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(225, 225, 225))
    $penBtnRim = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(195, 195, 195), 1)
    foreach ($by in @(12, 31, 49)) {
        $g.FillEllipse($brushBtn, 215, $by - 5, 12, 12)
        $g.DrawEllipse($penBtnRim, 215, $by - 5, 12, 12)
    }
    $penPlacket.Dispose(); $penWrinkle.Dispose(); $brushBtn.Dispose(); $penBtnRim.Dispose()
})
$pnlContrastBox.Controls.Add($pnlShirtRef)

$lblContrast = New-Object System.Windows.Forms.Label
$lblContrast.Text = "Contrast:"
$lblContrast.Location = New-Object System.Drawing.Point(15, 114)
$lblContrast.AutoSize = $true
$lblContrast.ForeColor = [System.Drawing.Color]::Yellow
$lblContrast.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlContrastBox.Controls.Add($lblContrast)

$trackContrast = New-Object System.Windows.Forms.TrackBar
$trackContrast.Location = New-Object System.Drawing.Point(105, 108)
$trackContrast.Size = New-Object System.Drawing.Size(350, 45)
$trackContrast.Minimum = 0
$trackContrast.Maximum = 100
$trackContrast.Value = 58
$trackContrast.TickFrequency = 10
$trackContrast.BackColor = [System.Drawing.Color]::Black
$pnlContrastBox.Controls.Add($trackContrast)

$pnlContrastTracker = New-Object System.Windows.Forms.Panel
$pnlContrastTracker.Location = New-Object System.Drawing.Point(115, 88)
$pnlContrastTracker.Size = New-Object System.Drawing.Size(330, 20)
$pnlContrastTracker.BackColor = [System.Drawing.Color]::Transparent
$pnlContrastTracker.Enabled = $false
$pnlContrastTracker.Add_Paint({
    param($s, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $val = $trackContrast.Value
    $w = $s.Width
    $xPos = [int](($val / 100.0) * $w)
    $brushGreen = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 255, 128))
    $font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
    $text = "$val%"
    $textSize = $g.MeasureString($text, $font)
    $textX = $xPos - ($textSize.Width / 2)
    if ($textX -lt 0) { $textX = 0 }
    if ($textX + $textSize.Width -gt $w) { $textX = $w - $textSize.Width }
    [void]($g.DrawString($text, $font, $brushGreen, $textX, 0))
    $brushGreen.Dispose(); $font.Dispose()
})
$pnlContrastBox.Controls.Add($pnlContrastTracker)
$pnlContrastTracker.BringToFront()

$trackContrast.add_Scroll({
    $pnlContrastTracker.Invalidate()
    Set-DisplayContrast $trackContrast.Value
})

# BRIGHTNESS SECTION
$pnlBrightBox = New-YellowBox 16 256 472 162
$form.Controls.Add($pnlBrightBox)

$lblBrightTitle = New-Object System.Windows.Forms.Label
$lblBrightTitle.Text = "2. BRIGHTNESS (Adjust until fading 'X' is barely visible)"
$lblBrightTitle.Location = New-Object System.Drawing.Point(12, 8)
$lblBrightTitle.AutoSize = $true
$lblBrightTitle.ForeColor = [System.Drawing.Color]::Yellow
$lblBrightTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlBrightBox.Controls.Add($lblBrightTitle)

$pnlDarkXRef = New-Object System.Windows.Forms.Panel
$pnlDarkXRef.Location = New-Object System.Drawing.Point(15, 34)
$pnlDarkXRef.Size = New-Object System.Drawing.Size(442, 62)
$pnlDarkXRef.BackColor = [System.Drawing.Color]::FromArgb(14, 14, 14)
$pnlDarkXRef.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $penX = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(38, 38, 38), 4)
    $cx = 221; $cy = 31; $sz = 18
    $g.DrawLine($penX, $cx - $sz, $cy - $sz, $cx + $sz, $cy + $sz)
    $g.DrawLine($penX, $cx + $sz, $cy - $sz, $cx - $sz, $cy + $sz)
    $penX.Dispose()
})
$pnlBrightBox.Controls.Add($pnlDarkXRef)

$lblBright = New-Object System.Windows.Forms.Label
$lblBright.Text = "Brightness:"
$lblBright.Location = New-Object System.Drawing.Point(15, 114)
$lblBright.AutoSize = $true
$lblBright.ForeColor = [System.Drawing.Color]::Yellow
$lblBright.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlBrightBox.Controls.Add($lblBright)

$trackBright = New-Object System.Windows.Forms.TrackBar
$trackBright.Location = New-Object System.Drawing.Point(105, 108)
$trackBright.Size = New-Object System.Drawing.Size(350, 45)
$trackBright.Minimum = 0
$trackBright.Maximum = 100
$trackBright.Value = 39
$trackBright.TickFrequency = 10
$trackBright.BackColor = [System.Drawing.Color]::Black
$pnlBrightBox.Controls.Add($trackBright)

$pnlBrightTracker = New-Object System.Windows.Forms.Panel
$pnlBrightTracker.Location = New-Object System.Drawing.Point(115, 88)
$pnlBrightTracker.Size = New-Object System.Drawing.Size(330, 20)
$pnlBrightTracker.BackColor = [System.Drawing.Color]::Transparent
$pnlBrightTracker.Enabled = $false
$pnlBrightTracker.Add_Paint({
    param($s, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $val = $trackBright.Value
    $w = $s.Width
    $xPos = [int](($val / 100.0) * $w)
    $brushGreen = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0, 255, 128))
    $font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
    $text = "$val%"
    $textSize = $g.MeasureString($text, $font)
    $textX = $xPos - ($textSize.Width / 2)
    if ($textX -lt 0) { $textX = 0 }
    if ($textX + $textSize.Width -gt $w) { $textX = $w - $textSize.Width }
    [void]($g.DrawString($text, $font, $brushGreen, $textX, 0))
    $brushGreen.Dispose(); $font.Dispose()
})
$pnlBrightBox.Controls.Add($pnlBrightTracker)
$pnlBrightTracker.BringToFront()

$trackBright.add_Scroll({
    $pnlBrightTracker.Invalidate()
    Set-DisplayBrightness $trackBright.Value
})

# BROWSER & DPI SCALING
$pnlBrowserBox = New-YellowBox 16 426 472 125
$form.Controls.Add($pnlBrowserBox)

$lblBrowserTitle = New-Object System.Windows.Forms.Label
$lblBrowserTitle.Text = "3. BROWSER & SYSTEM DPI SCALING"
$lblBrowserTitle.Location = New-Object System.Drawing.Point(12, 8)
$lblBrowserTitle.AutoSize = $true
$lblBrowserTitle.ForeColor = [System.Drawing.Color]::Yellow
$lblBrowserTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlBrowserBox.Controls.Add($lblBrowserTitle)

$scaleOptions = @("1.00", "1.05", "1.10", "1.15", "1.16", "1.20", "1.25", "1.30", "1.35", "1.40", "1.45", "1.50", "1.60", "1.70", "1.80", "1.90", "2.00")
$dpiOptions   = @("100", "125", "150", "175", "200")

$lblFF = New-Object System.Windows.Forms.Label
$lblFF.Text = "Firefox:"
$lblFF.Location = New-Object System.Drawing.Point(15, 42)
$lblFF.AutoSize = $true
$lblFF.ForeColor = [System.Drawing.Color]::Yellow
$lblFF.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlBrowserBox.Controls.Add($lblFF)

$cmbFF = New-YellowComboBox 95 38 95 $scaleOptions "1.16"
$pnlBrowserBox.Controls.Add($cmbFF)

$lblChrome = New-Object System.Windows.Forms.Label
$lblChrome.Text = "Chrome:"
$lblChrome.Location = New-Object System.Drawing.Point(225, 42)
$lblChrome.AutoSize = $true
$lblChrome.ForeColor = [System.Drawing.Color]::Yellow
$lblChrome.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlBrowserBox.Controls.Add($lblChrome)

$cmbChrome = New-YellowComboBox 325 38 95 $scaleOptions "1.00"
$pnlBrowserBox.Controls.Add($cmbChrome)

$lblEdge = New-Object System.Windows.Forms.Label
$lblEdge.Text = "Edge:"
$lblEdge.Location = New-Object System.Drawing.Point(15, 82)
$lblEdge.AutoSize = $true
$lblEdge.ForeColor = [System.Drawing.Color]::Yellow
$lblEdge.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlBrowserBox.Controls.Add($lblEdge)

$cmbEdge = New-YellowComboBox 95 78 95 $scaleOptions "1.00"
$pnlBrowserBox.Controls.Add($cmbEdge)

$lblDPI = New-Object System.Windows.Forms.Label
$lblDPI.Text = "Win DPI %:"
$lblDPI.Location = New-Object System.Drawing.Point(225, 82)
$lblDPI.AutoSize = $true
$lblDPI.ForeColor = [System.Drawing.Color]::Yellow
$lblDPI.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$pnlBrowserBox.Controls.Add($lblDPI)

$cmbDPI = New-YellowComboBox 325 78 95 $dpiOptions "125"
$pnlBrowserBox.Controls.Add($cmbDPI)

$cmbDPI.Add_SelectedIndexChanged({
    if (-not $script:isInitializing -and $cmbDPI.SelectedItem) {
        $dpPath = Join-Path $appDir "setdpi.exe"
        if (Test-Path $dpPath) {
            [void](Start-Process $dpPath -ArgumentList "$($cmbDPI.SelectedItem)" -WindowStyle Hidden)
        }
    }
})

# TIMERS & NOTIFY ICON
$breakTimer = New-Object System.Windows.Forms.Timer
$restEndTimer = New-Object System.Windows.Forms.Timer

$breakTimer.Add_Tick({
    $breakTimer.Stop()
    $secs = if ($cmbBreakSecs.SelectedItem) { [int]$cmbBreakSecs.SelectedItem } else { 20 }

    [Console]::Beep(941, 150)
    Start-Sleep -Milliseconds 50
    [Console]::Beep(1336, 150)

    $alertTitle = "20-20-20 Eye Break ($($cmbProfile.Text))"
    $alertMsg = "Look 20 feet away for $secs seconds!"

    $notifyIcon.ShowBalloonTip(5000, $alertTitle, $alertMsg, [System.Windows.Forms.ToolTipIcon]::Info)

    try {
        $synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
        $synth.Volume = 100
        $synth.Rate = 0
        $synth.SelectVoice("Microsoft Zira Desktop")
        $builder = New-Object System.Speech.Synthesis.PromptBuilder
        $builder.AppendText($alertMsg)
        $synth.Speak($builder)
        $synth.Dispose()
    } catch {}

    $restEndTimer.Interval = $secs * 1000
    $restEndTimer.Start()
})

$restEndTimer.Add_Tick({
    $restEndTimer.Stop()
    [Console]::Beep(800, 200)

    $completionMsg = "Back to work! Timer restarted."
    $notifyIcon.ShowBalloonTip(3000, "Eye Break Complete", $completionMsg, [System.Windows.Forms.ToolTipIcon]::None)

    try {
        $synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
        $synth.Volume = 100
        $synth.Rate = 0
        $synth.SelectVoice("Microsoft Zira Desktop")
        $builder = New-Object System.Speech.Synthesis.PromptBuilder
        $builder.AppendText($completionMsg)
        $synth.Speak($builder)
        $synth.Dispose()
    } catch {}

    $breakTimer.Start()
})

$lblBreakMins = New-Object System.Windows.Forms.Label
$lblBreakMins.Text = "Break Every (min):"
$lblBreakMins.Location = New-Object System.Drawing.Point(15, 560)
$lblBreakMins.AutoSize = $true
$lblBreakMins.ForeColor = [System.Drawing.Color]::Yellow
$lblBreakMins.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($lblBreakMins)

$minsOptions = @("1", "2", "10", "15", "20", "25", "30", "45", "60")
$cmbBreakMins = New-YellowComboBox 175 555 75 $minsOptions "20"
$form.Controls.Add($cmbBreakMins)

$lblBreakSecsText = New-Object System.Windows.Forms.Label
$lblBreakSecsText.Text = "Rest (sec):"
$lblBreakSecsText.Location = New-Object System.Drawing.Point(270, 560)
$lblBreakSecsText.AutoSize = $true
$lblBreakSecsText.ForeColor = [System.Drawing.Color]::Yellow
$lblBreakSecsText.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($lblBreakSecsText)

$secsOptions = @("10", "15", "20", "25", "30")
$cmbBreakSecs = New-YellowComboBox 360 555 95 $secsOptions "20"
$form.Controls.Add($cmbBreakSecs)

function Update-BreakTimer($mins, $secs, $profileName) {
    $breakTimer.Stop()
    $restEndTimer.Stop()
    $ms = [int]$mins * 60 * 1000
    if ($ms -gt 0) {
        $breakTimer.Interval = $ms
        $breakTimer.Start()
    }
}

# ==============================================================================
# NOTIFY ICON SETUP
# ==============================================================================
$notifyIcon = New-Object System.Windows.Forms.NotifyIcon
$notifyIcon.Icon = $customIcon
$notifyIcon.Text = "Godlu Eye Comfort v3.0 - Display & Eye-Care Calibration"
$notifyIcon.Visible = $true

# ==============================================================================
# 9. REGISTERHOTKEY & MESSAGE FILTER SETUP (CTRL + ALT + Z)
# ==============================================================================
$MOD_ALT = 0x0001
$MOD_CONTROL = 0x0002
$VK_Z = 0x5A
$HOTKEY_ID = 9001

$form.Add_HandleCreated({
    [void][SafeHotkey]::RegisterHotKey($form.Handle, $HOTKEY_ID, ($MOD_CONTROL -bor $MOD_ALT), $VK_Z)
})

$filterCode = @"
using System;
using System.Diagnostics;
using System.Windows.Forms;
using Microsoft.Win32;

public class HotkeyMessageFilter : IMessageFilter {
    private const int WM_HOTKEY = 0x0312;
    private int targetId;

    public HotkeyMessageFilter(int id) {
        this.targetId = id;
    }

    public bool PreFilterMessage(ref Message m) {
        if (m.Msg == WM_HOTKEY && m.WParam.ToInt32() == targetId) {
            ToggleMagnifier();
            return true;
        }
        return false;
    }

    private void ToggleMagnifier() {
        try {
            Process[] procs = Process.GetProcessesByName("Magnify");
            if (procs.Length == 0) {
                using (RegistryKey key = Registry.CurrentUser.CreateSubKey(@"Software\Microsoft\ScreenMagnifier")) {
                    if (key != null) {
                        key.SetValue("MagnificationMode", 3, RegistryValueKind.DWord);
                        key.SetValue("Magnification", 200, RegistryValueKind.DWord);
                        key.SetValue("FollowMouse", 1, RegistryValueKind.DWord);
                    }
                }
                Process.Start("Magnify.exe");
            } else {
                foreach (var p in procs) {
                    p.Kill();
                }
            }
        } catch {}
    }
}
"@
Add-Type -TypeDefinition $filterCode -ReferencedAssemblies System.Windows.Forms
$msgFilter = New-Object HotkeyMessageFilter($HOTKEY_ID)
[System.Windows.Forms.Application]::AddMessageFilter($msgFilter)

# ==============================================================================
# 10. TRAY MENU SETUP
# ==============================================================================
function Show-CalibrationWindow {
    $form.ShowInTaskbar = $true
    $form.Visible = $true
    $form.WindowState = [System.Windows.Forms.FormWindowState]::Normal
    $form.TopMost = $true
    $form.BringToFront()
    $form.Activate()
    $form.TopMost = $false
}

$trayMenu = New-Object System.Windows.Forms.ContextMenuStrip

$menuOpen = New-Object System.Windows.Forms.ToolStripMenuItem("Open Calibration Panel")
$menuOpen.Add_Click({
    Show-CalibrationWindow
})
[void]$trayMenu.Items.Add($menuOpen)

$menuExit = New-Object System.Windows.Forms.ToolStripMenuItem("Exit Eye Care")
$menuExit.Add_Click({
    [void][SafeHotkey]::UnregisterHotKey($form.Handle, $HOTKEY_ID)
    $magProc = Get-Process -Name "Magnify" -ErrorAction SilentlyContinue
    if ($magProc) { $magProc | Stop-Process -Force -ErrorAction SilentlyContinue }
    $notifyIcon.Visible = $false
    $notifyIcon.Dispose()
    if ($global:mutex) {
        try { $global:mutex.ReleaseMutex() } catch {}
        $global:mutex.Dispose()
    }
    [System.Windows.Forms.Application]::Exit()
})
[void]$trayMenu.Items.Add($menuExit)

$notifyIcon.ContextMenuStrip = $trayMenu

$notifyIcon.Add_MouseClick({
    param($sender, $e)
    if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
        Show-CalibrationWindow
    }
})

# ==============================================================================
# 11. PROFILE APPLICATION
# ==============================================================================
$script:isInitializing = $true

function Apply-ProfileSettings($profileName) {
    if ($presets.ContainsKey($profileName)) {
        $p = $presets[$profileName]
        $trackContrast.Value = [Math]::Min(100, [Math]::Max(0, [int]$p.Contrast))
        $pnlContrastTracker.Invalidate()

        $trackBright.Value = [Math]::Min(100, [Math]::Max(0, [int]$p.Brightness))
        $pnlBrightTracker.Invalidate()

        if ($cmbFF.Items.Contains($p.FF)) { $cmbFF.SelectedItem = $p.FF }
        if ($cmbChrome.Items.Contains($p.Chrome)) { $cmbChrome.SelectedItem = $p.Chrome }
        if ($cmbEdge.Items.Contains($p.Edge)) { $cmbEdge.SelectedItem = $p.Edge }
        if ($cmbDPI.Items.Contains($p.DPI)) { $cmbDPI.SelectedItem = $p.DPI }
        if ($cmbBreakMins.Items.Contains([string]$p.BreakMins)) { $cmbBreakMins.SelectedItem = [string]$p.BreakMins }
        if ($cmbBreakSecs.Items.Contains([string]$p.BreakSeconds)) { $cmbBreakSecs.SelectedItem = [string]$p.BreakSeconds }

        Set-DisplayContrast $trackContrast.Value
        Set-DisplayBrightness $trackBright.Value
        Update-BreakTimer $p.BreakMins $p.BreakSeconds $profileName

        $payload = @{
            LastActive = $profileName
            Profiles   = $presets
        }
        [void]($payload | ConvertTo-Json -Depth 4 | Set-Content $presetFile -Encoding UTF8)
    }
}

$cmbProfile.Add_SelectedIndexChanged({
    if (-not $script:isInitializing -and $cmbProfile.SelectedItem) {
        Apply-ProfileSettings $cmbProfile.SelectedItem.ToString()
    }
})

# ==============================================================================
# 12. HELPER TO CREATE SHORTCUTS RELIABLY (.PS1 & .EXE COMPATIBLE)
# ==============================================================================
function Invoke-ShellRefresh {
    try {
        Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public class ShellRefreshHelper {
    [DllImport("shell32.dll", CharSet = CharSet.Auto)]
    public static extern void SHChangeNotify(int wEventId, uint uFlags, IntPtr dwItem1, IntPtr dwItem2);
}
"@ -ErrorAction SilentlyContinue
        [ShellRefreshHelper]::SHChangeNotify(0x08000000, 0x0000, [IntPtr]::Zero, [IntPtr]::Zero)
    } catch {}
}

function New-EyeCareShortcut($ShortcutPath, $TargetFile) {
    if ([string]::IsNullOrEmpty($TargetFile) -or -not (Test-Path $TargetFile)) { return }
    $wsh = New-Object -ComObject WScript.Shell
    $sc = $wsh.CreateShortcut($ShortcutPath)
    if ($TargetFile -like "*.exe") {
        $sc.TargetPath = $TargetFile
        $sc.Arguments = ""
    } else {
        $sc.TargetPath = Join-Path $PSHOME "powershell.exe"
        $sc.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$TargetFile`" -BackgroundRun"
    }
    $sc.WorkingDirectory = $appDir
    if (Test-Path $iconPath) { $sc.IconLocation = "$iconPath,0" }
    $sc.Description = "Godlu Eye Comfort - Adjust display settings for eye comfort"
    $sc.WindowStyle = 7
    $sc.Save()
    Invoke-ShellRefresh
}

# ==============================================================================
# 13. RESET WINDOWS / BROWSER DEFAULTS BUTTON (IN GAP ABOVE APPLY)
# ==============================================================================
$btnReset = New-Object System.Windows.Forms.Button
$btnReset.Text = "Reset Windows / Browser Defaults"
$btnReset.Location = New-Object System.Drawing.Point(95, 606)
$btnReset.Size = New-Object System.Drawing.Size(325, 44)
$btnReset.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 0)
$btnReset.ForeColor = [System.Drawing.Color]::Yellow
$btnReset.Font = New-Object System.Drawing.Font("Segoe UI", 10.5, [System.Drawing.FontStyle]::Bold)
$btnReset.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnReset.FlatAppearance.BorderColor = [System.Drawing.Color]::Yellow
$btnReset.FlatAppearance.BorderSize = 1

$btnReset.Add_Click({
    $answer = Show-HighContrastConfirm -Title "Confirm Reset to Defaults" -Message "Reset Windows DPI to 100%, restore baseline/neutral Brightness & Contrast, reset UI browser zoom fields to 1.00, and stop break timers?`n`nYour browser bookmarks, passwords, and profiles are not modified."
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }

    $breakTimer.Stop()
    $restEndTimer.Stop()

    $targetBright = 50
    $targetContrast = 50
    $targetDpi = "100"
    $targetZoom = "1.00"

    if (Test-Path $baselineFile) {
        try {
            $b = Get-Content $baselineFile -Raw | ConvertFrom-Json
            if ($null -ne $b.Brightness) { $targetBright = [int]$b.Brightness }
            if ($null -ne $b.Contrast)   { $targetContrast = [int]$b.Contrast }
            if ($b.DPI) { $targetDpi = [string]$b.DPI }
        } catch {}
    }

    $script:isInitializing = $true
    $trackBright.Value = [Math]::Min(100, [Math]::Max(0, $targetBright))
    $trackContrast.Value = [Math]::Min(100, [Math]::Max(0, $targetContrast))
    $pnlBrightTracker.Invalidate()
    $pnlContrastTracker.Invalidate()

    if ($cmbFF.Items.Contains($targetZoom))     { $cmbFF.SelectedItem = $targetZoom }
    if ($cmbChrome.Items.Contains($targetZoom)) { $cmbChrome.SelectedItem = $targetZoom }
    if ($cmbEdge.Items.Contains($targetZoom))   { $cmbEdge.SelectedItem = $targetZoom }
    if ($cmbDPI.Items.Contains($targetDpi))     { $cmbDPI.SelectedItem = $targetDpi }
    $script:isInitializing = $false

    Set-DisplayBrightness $trackBright.Value
    Set-DisplayContrast $trackContrast.Value

    $dpPath = Join-Path $appDir "setdpi.exe"
    if (Test-Path $dpPath) {
        try {
            [void](Start-Process $dpPath -ArgumentList "$targetDpi" -WindowStyle Hidden)
        } catch {}
    }

    $removeStartup = Show-HighContrastConfirm -Title "Remove Startup Shortcut" -Message "Also remove the Windows Startup shortcut before deleting the Godlu folder?"
    if ($removeStartup -eq [System.Windows.Forms.DialogResult]::Yes) {
        try {
            $startupDir = [Environment]::GetFolderPath("Startup")
            $lnkPath = Join-Path $startupDir "GodluEyeCareCalibration.lnk"
            if (Test-Path $lnkPath) { Remove-Item $lnkPath -Force -ErrorAction SilentlyContinue }
        } catch {}
    }

    Show-HighContrastInfo -Title "Reset Complete" -Message "Defaults restored.`n`nTo uninstall completely: exit Godlu Eye Comfort from the system tray and delete the Godlu folder."
})
$form.Controls.Add($btnReset)

# ==============================================================================
# 14. APPLY BUTTON
# ==============================================================================
$btnApply = New-Object System.Windows.Forms.Button
$btnApply.Text = "Apply, Save && Run in Tray"
$btnApply.Location = New-Object System.Drawing.Point(120, 675)
$btnApply.Size = New-Object System.Drawing.Size(275, 42)
$btnApply.BackColor = [System.Drawing.Color]::Black
$btnApply.ForeColor = [System.Drawing.Color]::Yellow
$btnApply.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$btnApply.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
$btnApply.FlatAppearance.BorderColor = [System.Drawing.Color]::Yellow
$btnApply.FlatAppearance.BorderSize = 1

$btnApply.Add_Click({
    Save-BaselineSnapshotOnce

    $rawName = $cmbProfile.Text.Trim() -replace '[^a-zA-Z]', ''
    if ($rawName.Length -gt 6) { $rawName = $rawName.Substring(0, 6) }

    if ([string]::IsNullOrWhiteSpace($rawName)) {
        [void][System.Windows.Forms.MessageBox]::Show("Please enter a profile name (1 to 6 letters only).", "Invalid Name", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
        return
    }

    $cmbProfile.Text = $rawName
    $contrastVal = $trackContrast.Value
    $brightVal   = $trackBright.Value
    $ffVal       = if ($cmbFF.SelectedItem) { $cmbFF.SelectedItem } else { "1.00" }
    $chVal       = if ($cmbChrome.SelectedItem) { $cmbChrome.SelectedItem } else { "1.00" }
    $edVal       = if ($cmbEdge.SelectedItem) { $cmbEdge.SelectedItem } else { "1.00" }
    $dpiVal      = if ($cmbDPI.SelectedItem) { $cmbDPI.SelectedItem } else { "100" }
    $bMinsVal    = if ($cmbBreakMins.SelectedItem) { [int]$cmbBreakMins.SelectedItem } else { 20 }
    $bSecsVal    = if ($cmbBreakSecs.SelectedItem) { [int]$cmbBreakSecs.SelectedItem } else { 20 }

    $presets[$rawName] = @{
        Contrast     = $contrastVal
        Brightness   = $brightVal
        FF           = $ffVal
        Chrome       = $chVal
        Edge         = $edVal
        DPI          = $dpiVal
        BreakMins    = $bMinsVal
        BreakSeconds = $bSecsVal
    }

    $payload = @{
        LastActive = $rawName
        Profiles   = $presets
    }
    [void]($payload | ConvertTo-Json -Depth 4 | Set-Content $presetFile -Encoding UTF8)

    if (-not $cmbProfile.Items.Contains($rawName)) {
        [void]$cmbProfile.Items.Add($rawName)
    }

    Apply-ProfileSettings $rawName

    try {
        $startupDir = [Environment]::GetFolderPath("Startup")
        $lnkPath = Join-Path $startupDir "GodluEyeCareCalibration.lnk"
        New-EyeCareShortcut -ShortcutPath $lnkPath -TargetFile $scriptPath
    } catch {}

    $form.ShowInTaskbar = $false
    $form.Hide()
})
$form.Controls.Add($btnApply)

$form.Add_FormClosing({
    param($sender, $e)
    if ($e.CloseReason -eq [System.Windows.Forms.CloseReason]::UserClosing) {
        $e.Cancel = $true
        $form.ShowInTaskbar = $false
        $form.Hide()
    }
})

# ==============================================================================
# 15. CREATE DESKTOP & STARTUP SHORTCUTS AUTOMATICALLY
# ==============================================================================
try {
    $wsh = New-Object -ComObject WScript.Shell
    $desktop = $wsh.SpecialFolders.Item("Desktop")
    if ([string]::IsNullOrEmpty($desktop)) {
        $desktop = [Environment]::GetFolderPath("Desktop")
    }
    $desktopShortcut = Join-Path $desktop "Godlu Eye Comfort.lnk"
    New-EyeCareShortcut -ShortcutPath $desktopShortcut -TargetFile $scriptPath

    $startupDir = [Environment]::GetFolderPath("Startup")
    $startupShortcut = Join-Path $startupDir "GodluEyeCareCalibration.lnk"
    New-EyeCareShortcut -ShortcutPath $startupShortcut -TargetFile $scriptPath
} catch {
    [System.Windows.Forms.MessageBox]::Show("Shortcut Error: $($_.Exception.Message)", "Debug")
}

# ==============================================================================
# 16. BOOT INITIALIZATION (FORCE HANDLE & TRAY ICON ON REBOOT)
# ==============================================================================
if ($cmbProfile.Items.Contains($lastActive)) {
    $cmbProfile.SelectedItem = $lastActive
} else {
    $cmbProfile.SelectedIndex = 0
}

Apply-ProfileSettings $cmbProfile.Text
$script:isInitializing = $false

# Force the underlying Win32 window handle creation so Ctrl+Alt+Z works immediately on silent boot
[void]$form.CreateControl()

$form.WindowState = [System.Windows.Forms.FormWindowState]::Minimized
$form.ShowInTaskbar = $false
$form.Hide()

$trayRefreshTimer = New-Object System.Windows.Forms.Timer
$trayRefreshTimer.Interval = 1500
$trayRefreshTimer.Add_Tick({
    $trayRefreshTimer.Stop()
    $trayRefreshTimer.Dispose()
    $notifyIcon.Visible = $false
    $notifyIcon.Visible = $true
})
$trayRefreshTimer.Start()

[System.Windows.Forms.Application]::Run($form)