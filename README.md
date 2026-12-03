# MSI Cyborg 15 Auto Keyboard Backlight (Windows)

A lightweight PowerShell utility for **MSI Cyborg 15 (A13V / A12V)** laptops that adds an automatic idle timeout and startup control for the single-color backlit keyboard.

## Why?
Unlike MSI laptops with per-key RGB and Mystic Light, the MSI Cyborg 15 uses a single-color Embedded Controller (EC) backlight with no built-in idle timeout in Windows or MSI Center.

## Features
- **Stays Off on Boot/Login:** Prevents the keyboard backlight from turning on automatically when Windows starts.
- **Custom Hotkey (`Alt + F8`):** Cycles brightness levels (`Off` → `Low` → `Medium` → `Max` → `Off`) while keeping state synced.
- **Auto Idle Timeout (Default: 3 Minutes):** Automatically turns off the backlight after inactivity and restores your exact chosen brightness on any key press or mouse movement.
- **Respects Manual Off:** If toggled `Off` via `Alt + F8`, typing will not turn it back on.

## Installation
1. Download or clone this repository.
2. Right-click **PowerShell** and select **Run as administrator**.
3. Run the installer:
   ```powershell
   Set-ExecutionPolicy Bypass -Scope Process -Force
   .\install-task.ps1
   ```

## Configuration
Edit `\$IdleTimeoutSeconds` at the top of `C:\Scripts\auto-backlight.ps1` (default is `180` seconds) and restart the task in **Task Scheduler**.

## Disclaimer
This script writes standard backlight brightness commands (`0xD3`, `0x80`–`0x83`) to the `MSI_ACPI` WMI interface. Tested on MSI Cyborg 15 A13V. Use at your own risk.
