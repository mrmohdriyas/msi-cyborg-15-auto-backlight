$IdleTimeoutSeconds = 180   # Default: 3 minutes (180 seconds)

Add-Type @"
using System;
using System.Runtime.InteropServices;

public class InputTracker {
    [StructLayout(LayoutKind.Sequential)]
    struct LASTINPUTINFO {
        public uint cbSize;
        public uint dwTime;
    }
    [DllImport("user32.dll")]
    static extern bool GetLastInputInfo(ref LASTINPUTINFO plii);

    [DllImport("user32.dll")]
    public static extern short GetAsyncKeyState(int vKey);

    public static uint GetIdleSeconds() {
        LASTINPUTINFO lii = new LASTINPUTINFO();
        lii.cbSize = (uint)Marshal.SizeOf(typeof(LASTINPUTINFO));
        GetLastInputInfo(ref lii);
        return ((uint)Environment.TickCount - lii.dwTime) / 1000;
    }
}
"@

function Set-MsiBacklight([string]$HexVal) {
    $msi = Get-WmiObject -Namespace root\wmi -Class MSI_ACPI
    $pkg = ([wmiclass]"root\wmi:Package_32").CreateInstance()
    $bytes = New-Object byte[] 32
    $bytes[0] = 0xD3
    $bytes[1] = [Convert]::ToByte($HexVal, 16)
    $pkg.Bytes = $bytes
    $msi.Set_Data($pkg) | Out-Null
}

# Levels cycle: "80" (Off) -> "81" (Low) -> "82" (Med) -> "83" (Max) -> "80" (Off)
$levels = @("80", "81", "82", "83")
$currentIndex = 1   # Starts at Low ("81") on boot
$isOffByIdle = $false
$f8WasDown = $false

# Set backlight to Low ("81") immediately when script starts
Set-MsiBacklight $levels[$currentIndex]

while ($true) {
    # Detect F8 press (VK_F8 = 0x77) to track Fn+F8 brightness cycle
    $f8State = [InputTracker]::GetAsyncKeyState(0x77)
    $f8IsDown = ($f8State -band 0x8000) -ne 0

    if ($f8IsDown -and -not $f8WasDown) {
        if ($isOffByIdle) {
            # Waking up directly via Fn+F8
            $isOffByIdle = $false
            $currentIndex = 1
        } else {
            # Advance cycle: Off -> Low -> Med -> Max -> Off
            $currentIndex = ($currentIndex + 1) % 4
        }
    }
    $f8WasDown = $f8IsDown

    $idle = [InputTracker]::GetIdleSeconds()
    $currentHex = $levels[$currentIndex]

    # 1. Idle timeout reached: only turn off if user currently has backlight ON ($currentIndex -ne 0)
    if (-not $isOffByIdle -and $currentIndex -ne 0 -and $idle -ge $IdleTimeoutSeconds) {
        Set-MsiBacklight "80"
        $isOffByIdle = $true
    }
    # 2. User pressed a key or moved mouse: restore the exact brightness level they had set
    elseif ($isOffByIdle -and $idle -lt $IdleTimeoutSeconds) {
        Set-MsiBacklight $currentHex
        $isOffByIdle = $false
    }

    Start-Sleep -Milliseconds 100
}
