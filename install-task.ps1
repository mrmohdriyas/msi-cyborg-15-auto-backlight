# Run as Administrator
$ScriptDir = "C:\Scripts"
$ScriptPath = "$ScriptDir\auto-backlight.ps1"

if (-not (Test-Path $ScriptDir)) {
    New-Item -ItemType Directory -Path $ScriptDir | Out-Null
}

Copy-Item -Path "$PSScriptRoot\auto-backlight.ps1" -Destination $ScriptPath -Force

$Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$ScriptPath`""
$Trigger = New-ScheduledTaskTrigger -AtLogOn
$Principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Highest
$Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Days 0)

Register-ScheduledTask -TaskName "MSI Auto Keyboard Backlight" -Action $Action -Trigger $Trigger -Principal $Principal -Settings $Settings -Force
Start-ScheduledTask -TaskName "MSI Auto Keyboard Backlight"

Write-Host "Installed and started 'MSI Auto Keyboard Backlight' successfully!" -ForegroundColor Green
