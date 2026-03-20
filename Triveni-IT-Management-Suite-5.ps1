<#
.SYNOPSIS
    Triveni IT Management Suite
    A centralized security dashboard for enforcing corporate policies.

.DESCRIPTION
    features:
    1. Gmail/Browser Sign-in Restriction (Registry)
    2. Download Blocking (Registry)
    3. Unauthorized App Blocking (Background Service)
    4. Hardware Report & Control (USB Blocking, System Scan)

.AUTHOR
    Triveni Software IT
#>

# --- Self-Elevation ---
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process PowerShell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    Exit
}

Add-Type -AssemblyName PresentationFramework

# ==========================================
#        BACKEND LOGIC
# ==========================================

# --- RAM OPTIMIZER SCRIPT (Base64) ---
# 1. SMART GLOBAL OPTIMIZER (TEST MODE - VISIBLE)
$Script_Test_Global = @'
# --- Auto-Generated Smart Global RAM Optimizer ---
if (-not ("MemoryTrimmer" -as [type])) {
    $code = @"
using System;
using System.Runtime.InteropServices;
using System.Diagnostics;
public class MemoryTrimmer {
    [DllImport("psapi.dll")]
    public static extern bool EmptyWorkingSet(IntPtr hProcess);
    public static void TrimProcess(int pid) {
        try {
            Process p = Process.GetProcessById(pid);
            EmptyWorkingSet(p.Handle);
        } catch { }
    }
}
"@
    Add-Type -TypeDefinition $code
}

$Exclusions = @(
    "Idle", "System", "Registry", "smss", "csrss", "wininit", "services", "lsass", 
    "winlogon", "fontdrvhost", "dwm", "Memory Compression", "MsMpEng", "taskmgr"
)

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "   GLOBAL SMART RAM OPTIMIZER (TESTING)   " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Target: Processes > 100 MB (Teams, Browsers, etc.)" -ForegroundColor Green
Write-Host "Action: Trim Working Set" -ForegroundColor Green
Write-Host "Excluding: Windows System Processes" -ForegroundColor Gray
Write-Host "Press Ctrl+C to stop." -ForegroundColor Yellow
Write-Host "------------------------------------------" -ForegroundColor Gray

try {
    while ($true) {
        $timestamp = Get-Date -Format "HH:mm:ss"
        $totalFreedCycle = 0
        $trimmedApps = @()

        # Find High Memory Processes
        $targets = Get-Process -ErrorAction SilentlyContinue | Where-Object { 
            $_.WorkingSet -gt 100MB -and 
            $_.ProcessName -notin $Exclusions 
        }

        if ($targets) {
            foreach ($proc in $targets) {
                $before = $proc.WorkingSet
                
                # TRIM
                [MemoryTrimmer]::TrimProcess($proc.Id)
                
                # Measure Savings
                try { $proc.Refresh(); $after = $proc.WorkingSet } catch { $after = $before }
                
                $saved = ($before - $after) / 1MB
                if ($saved -gt 10) {
                    $totalFreedCycle += $saved
                    $trimmedApps += "$($proc.ProcessName) (-$([math]::Round($saved,0))MB)"
                }
            }
        }

        if ($totalFreedCycle -gt 0) {
            Write-Host "[$timestamp] Freed $([math]::Round($totalFreedCycle, 0)) MB" -ForegroundColor Green -NoNewline
            if ($trimmedApps.Count -gt 0) {
                 Write-Host " | $($trimmedApps -join ', ')" -ForegroundColor DarkGray
            } else { Write-Host "" }
        }
        else {
             # Heartbeat to show it's not stuck
             Write-Host "." -NoNewline -ForegroundColor DarkGray
        }
        
        Start-Sleep -Seconds 3
    }
}
catch { 
    Write-Host "`nError in Loop: $_" -ForegroundColor Red
    Start-Sleep -Seconds 5
}
Write-Host "`nPress Enter to exit..." -ForegroundColor Yellow
Read-Host
'@

# 2. SMART GLOBAL OPTIMIZER (PERMANENT - SILENT)
$Script_Perm_Global = @'
# Global Smart Optimizer (Silent)
if (-not ("MemoryTrimmer" -as [type])) {
    $code = @"
using System;
using System.Runtime.InteropServices;
using System.Diagnostics;
public class MemoryTrimmer {
    [DllImport("psapi.dll")]
    public static extern bool EmptyWorkingSet(IntPtr hProcess);
    public static void TrimProcess(int pid) {
        try {
            Process p = Process.GetProcessById(pid);
            EmptyWorkingSet(p.Handle);
        } catch { }
    }
}
"@
    Add-Type -TypeDefinition $code
}

# Self-Hiding
$wCode = @"
using System; using System.Runtime.InteropServices;
public class WindowManager {
    [DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
"@
if (-not ("WindowManager" -as [type])) { Add-Type -TypeDefinition $wCode }
[WindowManager]::ShowWindow([WindowManager]::GetConsoleWindow(), 0)

$Exclusions = @(
    "Idle", "System", "Registry", "smss", "csrss", "wininit", "services", 
    "lsass", "winlogon", "fontdrvhost", "dwm", "Memory Compression", "MsMpEng"
)

while ($true) {
    try {
        # Find High Memory Processes (>100MB)
        $targets = Get-Process -ErrorAction SilentlyContinue | Where-Object { 
            $_.WorkingSet -gt 100MB -and 
            $_.ProcessName -notin $Exclusions 
        }
        
        if ($targets) {
            foreach ($proc in $targets) {
                [MemoryTrimmer]::TrimProcess($proc.Id)
            }
        }
    }
    catch { }
    
    Start-Sleep -Seconds 5
}
'@

# --- 1. GMAIL RESTRICTION ---
$GmailTargets = @(
    @{ Path = "HKLM:\SOFTWARE\Policies\Google\Chrome"; Name = "Chrome"; Type = "Chromium" }
    @{ Path = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"; Name = "Edge"; Type = "Chromium" }
    @{ Path = "HKLM:\SOFTWARE\Policies\BraveSoftware\Brave"; Name = "Brave"; Type = "Chromium" }
    @{ Path = "HKLM:\SOFTWARE\Policies\Opera"; Name = "Opera"; Type = "Chromium" }
    @{ Path = "HKLM:\SOFTWARE\Policies\Mozilla\Firefox"; Name = "Firefox"; Type = "Firefox" }
)
$AllowedDomains = @("Triveniglobalsoft.com", "triveni-tech.in")

function Get-GmailStatus {
    # Check one key (Chrome) as proxy
    $val = Get-ItemProperty -Path $GmailTargets[0].Path -Name "RestrictSigninToPattern" -ErrorAction SilentlyContinue
    return ($null -ne $val)
}

function Enable-GmailRestriction {
    $Pattern = ".*@(" + ($AllowedDomains | ForEach-Object { [Regex]::Escape($_.Trim().TrimStart("@")) }) -join "|" + ")"
    $DomainStr = $AllowedDomains -join ","
    
    foreach ($t in $GmailTargets) {
        if (!(Test-Path $t.Path)) { New-Item -Path $t.Path -Force | Out-Null }
        Set-ItemProperty -Path $t.Path -Name "AllowedDomainsForApps" -Value $DomainStr -Type String -Force
        if ($t.Type -eq "Chromium") {
            Set-ItemProperty -Path $t.Path -Name "RestrictSigninToPattern" -Value $Pattern -Type String -Force
            Set-ItemProperty -Path $t.Path -Name "BrowserSignin" -Value 1 -Type DWord -Force
        }
    }
    Restart-Browsers
}

function Disable-GmailRestriction {
    foreach ($t in $GmailTargets) {
        if (Test-Path $t.Path) {
            Remove-ItemProperty -Path $t.Path -Name "AllowedDomainsForApps" -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path $t.Path -Name "RestrictSigninToPattern" -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path $t.Path -Name "BrowserSignin" -ErrorAction SilentlyContinue
        }
    }
    Restart-Browsers
}

# --- 2. DOWNLOAD MONITOR ---
function Get-DownloadStatus {
    $val = Get-ItemProperty -Path $GmailTargets[0].Path -Name "DownloadRestrictions" -ErrorAction SilentlyContinue
    if ($val -and $val.DownloadRestrictions -ge 1) { return $true }
    return $false
}

function Enable-DownloadBlock {
    # Level 1 = Block malicious + dangerous types (.exe)
    foreach ($t in $GmailTargets) {
        if ($t.Type -eq "Chromium") {
            if (!(Test-Path $t.Path)) { New-Item -Path $t.Path -Force | Out-Null }
            Set-ItemProperty -Path $t.Path -Name "DownloadRestrictions" -Value 1 -Type DWord -Force
        }
    }
    Restart-Browsers
}

function Disable-DownloadBlock {
    foreach ($t in $GmailTargets) {
        if (Test-Path $t.Path) {
            Remove-ItemProperty -Path $t.Path -Name "DownloadRestrictions" -ErrorAction SilentlyContinue
        }
    }
    Restart-Browsers
}

# --- 3. APP BLOCKER (WATCHDOG) ---
$WatchdogPath = "C:\ProgramData\HardwareGuardian\BrowserGuard"
$TaskName = "HardwareGuardian-BrowserBlocker"

function Get-AppBlockStatus {
    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    return ($null -ne $task)
}

function Enable-AppBlocker {
    if (!(Test-Path $WatchdogPath)) { New-Item -Path $WatchdogPath -ItemType Directory -Force | Out-Null }
    
    # Create the internal script
    $ScriptContent = @'
$Blocked = @("Vivaldi", "Tor Browser", "Tor Project", "LibreWolf", "Arc Installer", "Epic Privacy", "Waterfox", "Pale Moon")
while($true){
    $procs = Get-Process -ErrorAction SilentlyContinue | Where-Object {$_.Path}
    foreach($p in $procs){
        $n = $p.MainModule.ProductName; $d = $p.MainModule.FileDescription
        foreach($b in $Blocked){
             if(($n -match $b) -or ($d -match $b)){ Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue }
        }
    }
    Start-Sleep -Seconds 3
}
'@
    Set-Content -Path "$WatchdogPath\Guard.ps1" -Value $ScriptContent
    
    # Register Task
    $Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$WatchdogPath\Guard.ps1`""
    $Trigger = New-ScheduledTaskTrigger -AtLogon
    $Principal = New-ScheduledTaskPrincipal -GroupId "BUILTIN\Administrators" -RunLevel Highest
    Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Principal $Principal -Force | Out-Null
    Start-ScheduledTask -TaskName $TaskName
}

function Disable-AppBlocker {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Remove-Item $WatchdogPath -Recurse -Force -ErrorAction SilentlyContinue
}

# --- 4. PORT 3002 MANAGER ---
function Get-Port3002Status {
    $rule = Get-NetFirewallRule -DisplayName "Allow Inbound Port 3002" -ErrorAction SilentlyContinue
    return ($null -ne $rule)
}

function Enable-Port3002 {
    # Inbound
    netsh advfirewall firewall add rule name="Allow Inbound Port 3002" dir=in action=allow protocol=TCP localport=3002 | Out-Null
    # Outbound
    netsh advfirewall firewall add rule name="Allow Outbound Port 3002" dir=out action=allow protocol=TCP localport=3002 | Out-Null
}

function Disable-Port3002 {
    netsh advfirewall firewall delete rule name="Allow Inbound Port 3002" | Out-Null
    netsh advfirewall firewall delete rule name="Allow Outbound Port 3002" | Out-Null
}

# --- 5. CLEANUP OPTIMIZED (STARTUP) ---
$Script_Cleanup_Bat = @'
@echo off
:: Note: This script is run via Scheduled Task with Highest Privileges, so no self-elevation check is needed.

:: ===============================
:: SYSTEM CLEANUP & OPTIMIZATION
:: ===============================

:: Clean User Temp folder completely
echo Cleaning User Temp folder...
rd /s /q "%temp%"
md "%temp%"

:: Clean Windows Temp folder completely
echo Cleaning Windows Temp folder...
rd /s /q "C:\Windows\Temp"
md "C:\Windows\Temp"

:: Delete Prefetch files
echo Cleaning Prefetch files...
del /s /q C:\Windows\Prefetch\*.* >nul 2>&1

:: Optimize Drives (Defrag for HDD, Trim for SSD)
echo Optimizing drive...
defrag C: /O

:: Flush DNS Cache
echo Flushing DNS cache...
ipconfig /flushdns

:: Show Free Physical Memory info
echo Checking Free Physical Memory...
wmic os get FreePhysicalMemory /format:value

:: Save Startup Programs list (for manual review)
echo Exporting startup program list to Desktop...
wmic startup get caption,command > "%USERPROFILE%\Desktop\Startup_Programs.txt"

:: Clear Recycle Bin
echo Clearing Recycle Bin...
rd /s /q C:\$Recycle.Bin >nul 2>&1

:: Run Disk Cleanup silently (if pre-configured with cleanmgr /sageset:1)
echo Running Disk Cleanup...
cleanmgr /sagerun:1

:: ===============================
:: FINISH
:: ===============================
echo.
echo ==========================================
echo All cleanup & optimization tasks completed!
echo ==========================================
:: No pause, exit immediately for silent operation
exit
'@

$Cleanup_InstallPath = "C:\ProgramData\Triveni\cleanup_optimized.bat"
$Cleanup_TaskName = "TriveniStartupCleanup"
$StartupPath_Legacy = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\cleanup_optimized.bat"

function Get-CleanupStatus {
    $task = Get-ScheduledTask -TaskName $Cleanup_TaskName -ErrorAction SilentlyContinue
    return ($null -ne $task)
}

function Install-Cleanup {
    # 1. Prepare File
    $Dir = [System.IO.Path]::GetDirectoryName($Cleanup_InstallPath)
    if (-not (Test-Path $Dir)) { New-Item -Path $Dir -ItemType Directory -Force | Out-Null }
    $Script_Cleanup_Bat | Out-File -FilePath $Cleanup_InstallPath -Encoding ASCII -Force
    
    # 2. cleanup legacy
    if (Test-Path $StartupPath_Legacy) { Remove-Item $StartupPath_Legacy -Force -ErrorAction SilentlyContinue }

    # 3. Register Task
    $Action = New-ScheduledTaskAction -Execute "cmd.exe" -Argument "/c `"$Cleanup_InstallPath`""
    $Trigger = New-ScheduledTaskTrigger -AtLogon
    
    # Run as current user but with Highest Privileges (admin)
    # Note: If current user is not admin, this might fail or prompt. 
    # But this script itself (Triveni Suite) runs as Admin, so we can register the task.
    # The task will run as the specific user.
    $User = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
    $Principal = New-ScheduledTaskPrincipal -UserId $User -LogonType Interactive -RunLevel Highest
    
    Register-ScheduledTask -TaskName $Cleanup_TaskName -Action $Action -Trigger $Trigger -Principal $Principal -Force | Out-Null
}

function Remove-Cleanup {
    Unregister-ScheduledTask -TaskName $Cleanup_TaskName -Confirm:$false -ErrorAction SilentlyContinue
    if (Test-Path $Cleanup_InstallPath) { Remove-Item $Cleanup_InstallPath -Force }
    if (Test-Path $StartupPath_Legacy) { Remove-Item $StartupPath_Legacy -Force }
}

# --- 6. REMOTE SECURITY (RDP) ---
function Get-RemoteSecStatus {
    $val = Get-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" -Name "fDisableClip" -ErrorAction SilentlyContinue
    return ($null -ne $val -and $val.fDisableClip -eq 1)
}

function Enable-RemoteSecurity {
    # Disable RDP Clipboard
    $RegPathRDP = "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services"
    if (!(Test-Path $RegPathRDP)) { New-Item -Path $RegPathRDP -Force | Out-Null }
    Set-ItemProperty -Path $RegPathRDP -Name "fDisableClip" -Value 1 -Type DWord -Force
    
    # Force Update
    gpupdate /force
}

function Disable-RemoteSecurity {
    # Enable RDP Clipboard (Set to 0)
    $RegPathRDP = "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services"
    Set-ItemProperty -Path $RegPathRDP -Name "fDisableClip" -Value 0 -Type DWord -Force

    # Force Update
    gpupdate /force
}

# --- 7. HARDWARE GUARDIAN (USB & REPORTS) ---
# Determine Report Path (D: or Desktop) - Requested by User
$LogDir = if (Test-Path D:\) { "D:\SystemAudit_Logs" } else { "$env:USERPROFILE\Desktop\SystemAudit_Logs" }
if (!(Test-Path $LogDir)) { New-Item -Path $LogDir -ItemType Directory -Force | Out-Null }
$HG_ReportFile = "$LogDir\SystemAuditReport.csv"
$HG_RegPath = "HKLM:\SYSTEM\CurrentControlSet\Services\USBSTOR"
$HG_TaskName = "SystemAuditMonitor"

function Get-HG_UsbStatus {
    if (-not (Test-Path $HG_RegPath)) { return "Unknown" }
    try {
        $Val = (Get-ItemProperty -Path $HG_RegPath).Start
        if ($Val -eq 4) { return "BLOCKED" }
        if ($Val -eq 3) { return "ALLOWED" }
        return "Custom($Val)"
    }
    catch { return "AccessDenied" }
}

function Get-HG_MonitorStatus {
    $task = Get-ScheduledTask -TaskName $HG_TaskName -ErrorAction SilentlyContinue
    return ($null -ne $task)
}

function Set-HG_UsbBlock {
    param([bool]$Block)
    try {
        if (-not (Test-Path $HG_RegPath)) { throw "Registry path not found." }
        $Val = if ($Block) { 4 } else { 3 }
        Set-ItemProperty -Path $HG_RegPath -Name "Start" -Value $Val -ErrorAction Stop
    }
    catch { [System.Windows.MessageBox]::Show("Error: $($_.Exception.Message)") }
}

function Generate-HG_Report {
    $DateTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    
    function Write-RL { param($S, $V) "$S,$V" | Out-File -FilePath $HG_ReportFile -Append -Encoding utf8 }
    
    if (-not (Test-Path $HG_ReportFile)) { "PROPERTY,VALUE" | Out-File -FilePath $HG_ReportFile -Encoding utf8 }
    
    Write-RL "" ""
    Write-RL "SCAN TIME" "$DateTime"
    Write-RL "USB STATUS" "$(Get-HG_UsbStatus)"

    
    try {
        $Net = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' } | Select-Object -First 1
        $NetStr = if ($Net) { "$($Net.Name) - Connected" } else { "Disconnected" }
        Write-RL "NETWORK" "$NetStr"
    }
    catch { Write-RL "NETWORK" "Error" }

    # Hardware
    try {
        $USB = Get-PnpDevice -Class 'USB' -Status 'OK' -ErrorAction SilentlyContinue
        if ($USB) { foreach ($Dev in $USB) { Write-RL "Device" "$($Dev.FriendlyName)" } }
    }
    catch {}

    # Installed Browsers Detection
    try {
        $BrowserList = @()
        
        # Check specific known paths
        if (Test-Path "$env:ProgramFiles\Google\Chrome\Application\chrome.exe") { $BrowserList += "Google Chrome" }
        if (Test-Path "$env:ProgramFiles (x86)\Google\Chrome\Application\chrome.exe") { $BrowserList += "Google Chrome (x86)" }
        
        if (Test-Path "$env:ProgramFiles\Mozilla Firefox\firefox.exe") { $BrowserList += "Mozilla Firefox" }
        if (Test-Path "$env:ProgramFiles (x86)\Mozilla Firefox\firefox.exe") { $BrowserList += "Mozilla Firefox (x86)" }
        
        if (Test-Path "$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe") { $BrowserList += "Brave Browser" }
        
        if (Test-Path "$env:LOCALAPPDATA\Programs\Opera\launcher.exe") { $BrowserList += "Opera" }
        if (Test-Path "$env:LOCALAPPDATA\Programs\Opera GX\launcher.exe") { $BrowserList += "Opera GX" }
        
        # Check Edge (almost always there)
        if (Test-Path "$env:ProgramFiles (x86)\Microsoft\Edge\Application\msedge.exe") { $BrowserList += "Microsoft Edge" }

        # Check Tor (often in user desktop or specific folders, hard to catch all but check common)
        if (Test-Path "$env:USERPROFILE\Desktop\Tor Browser\Browser\firefox.exe") { $BrowserList += "Tor Browser (Desktop)" }

        # Generic Registry Check for registered clients
        $RegBrowsers = Get-ChildItem "HKLM:\SOFTWARE\Clients\StartMenuInternet" -ErrorAction SilentlyContinue | ForEach-Object { (Get-ItemProperty $_.PSPath).'(default)' }
        foreach ($rb in $RegBrowsers) {
            if ($rb -notin $BrowserList) { $BrowserList += "$rb (Registry)" }
        }

        if ($BrowserList.Count -gt 0) {
            Write-RL "BROWSERS FOUND" "$($BrowserList -join '; ')"
        }
        else {
            Write-RL "BROWSERS" "None Detected (possibly portable or non-standard paths)"
        }
    }
    catch { Write-RL "BROWSERS" "Error checking browsers" }

    Write-RL "User" "$env:USERNAME"
    
    Invoke-Item $HG_ReportFile # Opens the file
}

function Install-HG_Monitor {
    $Me = $PSCommandPath
    # For monitor, we need to call THIS script with a special switch? 
    # Or we can just embed the HardwareGuardian logic as a small separate script if we want true background monitoring.
    # The original HardwareGuardian was standalone. 
    # Current request implies adding functionalities.
    # Let's create a small embedded watcher or just point to this script with an argument if specific.
    # For now, let's keep it simple: Monitor installs the specific watcher if we had it.
    # Since we are MERGING, we might not have a separate file.
    # If the user wants the exact behavior, we should probably output the monitor script to a file.
    
    $MonitorScript = "$PSScriptRoot\HG_Monitor.ps1"
    $Code = @"
    `$ErrorActionPreference = 'Stop'
    `$ReportFile = '$HG_ReportFile'
    # ... Simplified Monitor Logic ...
    # actually, let's just use the logic from HG:
    `$RegPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\USBSTOR'
    function Get-Status { return (Get-ItemProperty `$RegPath).Start }
    # ... We can just append a line to report every 4 hours?
    # Original HG re-scans.
    # For simplicity in this suite, let's just make the 'Monitor' button trigger a scheduled task that runs a generated script.
"@
    # TO KEEP IT CLEAN: I will skip complex monitor generation for this turn unless strictly needed, 
    # but the UI has "Install Monitor". I will implement a basic version that just logs status.
}
# Actually, let's replicate the original logic properly.
# We will drop a helper script for the monitor task.
function Install-HG_Task {
    $TaskScript = "$PSScriptRoot\SystemAudit_bg_monitor.ps1"
    $TaskContent = @'
# --- Background Monitor Script Content ---
# 1. Path Selection Logic
$LogDir = if (Test-Path D:\) { "D:\SystemAudit_Logs" } else { "$env:USERPROFILE\Desktop\SystemAudit_Logs" }
if (!(Test-Path $LogDir)) { New-Item -Path $LogDir -ItemType Directory -Force | Out-Null }
$ReportFile = "$LogDir\SystemAuditReport.csv"

# 2. Retention Policy (7 Days Auto-Delete)
if (Test-Path $ReportFile) {
    $FileAge = (Get-Date) - (Get-ItemProperty $ReportFile).CreationTime
    if ($FileAge.Days -ge 7) { 
        Remove-Item $ReportFile -Force 
        # Re-create header
        "PROPERTY,VALUE" | Out-File -FilePath $ReportFile -Encoding utf8
    }
}

$RegPath = "HKLM:\SYSTEM\CurrentControlSet\Services\USBSTOR"
$DateTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
function Write-L { param($S,$V) "$S,$V" | Out-File -FilePath $ReportFile -Append -Encoding utf8 }

try {
    $Val = (Get-ItemProperty -Path $RegPath).Start
    $Status = if ($Val -eq 4) { "BLOCKED" } else { "ALLOWED" }
    Write-L "MONITOR CHECK ($DateTime)" "USB is $Status"
} catch {}
'@
    Set-Content -Path $TaskScript -Value $TaskContent
    
    $Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -File `"$TaskScript`""
    $Trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Hours 4)
    $Principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
    Register-ScheduledTask -TaskName $HG_TaskName -Action $Action -Trigger $Trigger -Principal $Principal -Force | Out-Null
}

function Remove-HG_Task {
    Unregister-ScheduledTask -TaskName $HG_TaskName -Confirm:$false -ErrorAction SilentlyContinue
}

# --- UTILS ---
function Restart-Browsers {
    $bs = @("chrome", "msedge", "brave", "opera", "firefox")
    foreach ($b in $bs) { Stop-Process -Name $b -ErrorAction SilentlyContinue }
}

# ==========================================
#        GUI (XAML)
# ==========================================

$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Triveni IT Management Suite" Height="500" Width="800"
        WindowStartupLocation="CenterScreen" ResizeMode="CanMinimize"
        Background="#1E1E1E">
    
    <Window.Resources>        
        <Style TargetType="Button">
            <Setter Property="Background" Value="#333333"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="Padding" Value="10,5"/>
            <Setter Property="Margin" Value="5"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Style.Triggers>
                <Trigger Property="IsMouseOver" Value="True">
                    <Setter Property="Background" Value="#444444"/>
                </Trigger>
            </Style.Triggers>
        </Style>
        <Style TargetType="TextBlock">
            <Setter Property="Foreground" Value="#EEEEEE"/>
            <Setter Property="FontFamily" Value="Segoe UI"/>
        </Style>
        
        <!-- ROUNDED BUTTON STYLE -->
        <Style TargetType="Button" x:Key="RoundedBtn">
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="Padding" Value="10,6"/>
            <Setter Property="Margin" Value="0,5"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="border" CornerRadius="8" Background="{TemplateBinding Background}" BorderBrush="#55FFFFFF" BorderThickness="1">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="border" Property="BorderBrush" Value="White"/>
                                <Setter TargetName="border" Property="Effect">
                                    <Setter.Value>
                                        <DropShadowEffect Color="White" BlurRadius="10" ShadowDepth="0" Opacity="0.4"/>
                                    </Setter.Value>
                                </Setter>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <!-- CARD STYLE -->
        <Style x:Key="GlassCard" TargetType="Border">
            <Setter Property="Background" Value="#CC1E1E1E"/>
            <Setter Property="CornerRadius" Value="10"/>
            <Setter Property="Margin" Value="5"/>
            <Setter Property="Padding" Value="10"/>
            <Setter Property="BorderBrush" Value="#44FFFFFF"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Effect">
                <Setter.Value>
                    <DropShadowEffect Color="Black" BlurRadius="10" ShadowDepth="3" Opacity="0.5"/>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- HOVER ACTION STYLE -->
        <Style x:Key="HoverActions" TargetType="StackPanel">
            <Setter Property="Opacity" Value="0"/>
            <Setter Property="VerticalAlignment" Value="Center"/>
            <Setter Property="Margin" Value="10,0,0,0"/>
            <Style.Triggers>
                <DataTrigger Binding="{Binding IsMouseOver, RelativeSource={RelativeSource AncestorType=Border}}" Value="True">
                    <Setter Property="Opacity" Value="1"/>
                </DataTrigger>
            </Style.Triggers>
        </Style>
    </Window.Resources>

    <Grid>
        <!-- BACKGROUND IMAGE LAYER -->
        <Image x:Name="imgBg" Grid.RowSpan="3" Stretch="UniformToFill" HorizontalAlignment="Center" VerticalAlignment="Center" />

        <!-- CONTENT LAYER -->
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="60"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="30"/>
            </Grid.RowDefinitions>

        <!-- HEADER -->
        <Border Grid.Row="0" Padding="15">
            <Border.Background>
                <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                    <GradientStop Color="#005A9E" Offset="0.0"/>
                    <GradientStop Color="#003366" Offset="1.0"/>
                </LinearGradientBrush>
            </Border.Background>
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                <!-- Icon Placeholder -->
                <Image x:Name="imgHeader" Width="30" Height="30" Margin="0,0,10,0"/>
                <StackPanel>
                    <TextBlock Text="TRIVENI IT MANAGEMENT SUITE" FontSize="18" FontWeight="Bold" Foreground="White"/>
                    <TextBlock Text="Enterprise Security &amp; Policy Control" FontSize="12" Foreground="#CCDDFF"/>
                </StackPanel>
            </StackPanel>
        </Border>

        <!-- MAIN CONTENT (List) -->
        <ScrollViewer Grid.Row="1" Margin="20,10" VerticalScrollBarVisibility="Auto">
            <StackPanel>

            <!-- LIST ITEM 1: GMAIL POLICY -->
            <Border Style="{StaticResource GlassCard}">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    
                    <!-- Info Left -->
                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,5">
                            <TextBlock Text="Gmail Access" FontSize="16" FontWeight="SemiBold" Foreground="#3399FF" Margin="0,0,10,0"/>
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="STATUS: " FontWeight="Bold" FontSize="11" Opacity="0.6"/>
                                <TextBlock Name="lblGmailStatus" Text="CHECKING..." FontWeight="Bold" FontSize="11" Foreground="White"/>
                            </StackPanel>
                        </StackPanel>
                        <TextBlock Text="Restricts browser sign-in to specific corporate domains." FontSize="12" Opacity="0.7"/>
                    </StackPanel>

                    <!-- Actions Right (Hidden by Default) -->
                    <StackPanel Grid.Column="1" Orientation="Horizontal" Style="{StaticResource HoverActions}">
                        <Button Name="btnGmailEnable" Content="Enable" Background="#2D8A4E" Style="{StaticResource RoundedBtn}" Width="80"/>
                        <Button Name="btnGmailDisable" Content="Unlock" Background="#C93C37" Style="{StaticResource RoundedBtn}" Width="80" Margin="10,0,0,0"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LIST ITEM 2: RAM OPTIMIZER -->
            <Border Style="{StaticResource GlassCard}">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    
                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,5">
                            <TextBlock Text="RAM Optimizer" FontSize="16" FontWeight="SemiBold" Foreground="#3399FF" Margin="0,0,10,0"/>
                            <TextBlock Text="READY" FontWeight="Bold" FontSize="11" Foreground="LightGreen" VerticalAlignment="Center"/>
                        </StackPanel>
                        <TextBlock Text="Frees up memory by trimming background processes." FontSize="12" Opacity="0.7"/>
                    </StackPanel>
                    
                    <StackPanel Grid.Column="1" Orientation="Horizontal" Style="{StaticResource HoverActions}">
                        <Button Name="btnRamTest" Content="Test" Background="#E0A800" Style="{StaticResource RoundedBtn}" Width="60" Margin="0,0,5,0" ToolTip="Run Visible Optimization"/>
                        <Button Name="btnRamInstall" Content="Install" Background="#2D8A4E" Style="{StaticResource RoundedBtn}" Width="60" Margin="0,0,5,0" ToolTip="Install Background Service"/>
                        <Button Name="btnRamRemove" Content="Remove" Background="#C93C37" Style="{StaticResource RoundedBtn}" Width="60" ToolTip="Remove All"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LIST ITEM 3: PORT 3002 ACCESS -->
            <Border Style="{StaticResource GlassCard}">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    
                    <!-- Info Left -->
                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,5">
                            <TextBlock Text="Port 3002 Access" FontSize="16" FontWeight="SemiBold" Foreground="#3399FF" Margin="0,0,10,0"/>
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="STATUS: " FontWeight="Bold" FontSize="11" Opacity="0.6"/>
                                <TextBlock Name="lblPortStatus" Text="CHECKING..." FontWeight="Bold" FontSize="11" Foreground="White"/>
                            </StackPanel>
                        </StackPanel>
                        <TextBlock Text="Allows TCP inbound/outbound traffic on port 3002." FontSize="12" Opacity="0.7"/>
                    </StackPanel>

                    <!-- Actions Right (Hidden by Default) -->
                    <StackPanel Grid.Column="1" Orientation="Horizontal" Style="{StaticResource HoverActions}">
                        <Button Name="btnPortAllow" Content="Allow" Background="#2D8A4E" Style="{StaticResource RoundedBtn}" Width="80"/>
                        <Button Name="btnPortRemove" Content="Block" Background="#C93C37" Style="{StaticResource RoundedBtn}" Width="80" Margin="10,0,0,0"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LIST ITEM 4: STARTUP CLEANUP -->
            <Border Style="{StaticResource GlassCard}">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    
                    <!-- Info Left -->
                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,5">
                            <TextBlock Text="Startup Cleanup" FontSize="16" FontWeight="SemiBold" Foreground="#3399FF" Margin="0,0,10,0"/>
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="STATUS: " FontWeight="Bold" FontSize="11" Opacity="0.6"/>
                                <TextBlock Name="lblCleanupStatus" Text="CHECKING..." FontWeight="Bold" FontSize="11" Foreground="White"/>
                            </StackPanel>
                        </StackPanel>
                        <TextBlock Text="Runs system optimization &amp; cleanup script at every login." FontSize="12" Opacity="0.7"/>
                    </StackPanel>

                    <!-- Actions Right (Hidden by Default) -->
                    <StackPanel Grid.Column="1" Orientation="Horizontal" Style="{StaticResource HoverActions}">
                        <Button Name="btnCleanupInstall" Content="Install" Background="#2D8A4E" Style="{StaticResource RoundedBtn}" Width="80"/>
                        <Button Name="btnCleanupRemove" Content="Remove" Background="#C93C37" Style="{StaticResource RoundedBtn}" Width="80" Margin="10,0,0,0"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LIST ITEM 5: REMOTE SECURITY (RDP) -->
            <Border Style="{StaticResource GlassCard}">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    
                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,5">
                            <TextBlock Text="Remote Security" FontSize="16" FontWeight="SemiBold" Foreground="#3399FF" Margin="0,0,10,0"/>
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="STATUS: " FontWeight="Bold" FontSize="11" Opacity="0.6"/>
                                <TextBlock Name="lblRemoteStatus" Text="CHECKING..." FontWeight="Bold" FontSize="11" Foreground="White"/>
                            </StackPanel>
                        </StackPanel>
                        <TextBlock Text="Blocks RDP Clipboard sharing &amp; remote copy/paste." FontSize="12" Opacity="0.7"/>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" Style="{StaticResource HoverActions}">
                        <Button Name="btnRemoteSecure" Content="Secure" Background="#2D8A4E" Style="{StaticResource RoundedBtn}" Width="80"/>
                        <Button Name="btnRemoteRevert" Content="Revert" Background="#C93C37" Style="{StaticResource RoundedBtn}" Width="80" Margin="10,0,0,0"/>
                    </StackPanel>
                </Grid>
            </Border>

            <!-- LIST ITEM 6: HARDWARE GUARDIAN -->
            <Border Style="{StaticResource GlassCard}">
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    
                    <StackPanel Grid.Column="0" VerticalAlignment="Center">
                        <StackPanel Orientation="Horizontal" Margin="0,0,0,5">
                            <TextBlock Text="System Audit &amp; Security" FontSize="16" FontWeight="SemiBold" Foreground="#3399FF" Margin="0,0,10,0"/>
                            <StackPanel Orientation="Horizontal">
                                <TextBlock Text="USB: " FontWeight="Bold" FontSize="11" Opacity="0.6"/>
                                <TextBlock Name="lblUsbStatus" Text="CHECKING..." FontWeight="Bold" FontSize="11" Foreground="White" Margin="0,0,10,0"/>
                                
                                <TextBlock Text="MONITOR: " FontWeight="Bold" FontSize="11" Opacity="0.6"/>
                                <TextBlock Name="lblMonitorStatus" Text="CHECKING..." FontWeight="Bold" FontSize="11" Foreground="White"/>
                            </StackPanel>
                        </StackPanel>
                        <TextBlock Text="Manage USB Access, Generate Reports &amp; Monitor Hardware." FontSize="12" Opacity="0.7"/>
                    </StackPanel>

                    <StackPanel Grid.Column="1" Orientation="Horizontal" Style="{StaticResource HoverActions}">
                        <Button Name="btnScanReport" Content="Scan Report" Background="#0078D7" Style="{StaticResource RoundedBtn}" Width="90" Margin="0,0,5,0"/>
                        <Button Name="btnUsbLock" Content="Lock USB" Background="#C93C37" Style="{StaticResource RoundedBtn}" Width="70" Margin="0,0,5,0"/>
                        <Button Name="btnUsbUnlock" Content="Unlock" Background="#2D8A4E" Style="{StaticResource RoundedBtn}" Width="70" Margin="0,0,5,0"/>
                        <Button Name="btnMonitorToggle" Content="Install Mon" Background="#E0A800" Style="{StaticResource RoundedBtn}" Width="80"/>
                    </StackPanel>
                </Grid>
            </Border>





            </StackPanel>
        </ScrollViewer>

        <!-- FOOTER -->
        <TextBlock Grid.Row="2" Text="v1.0.0 | Triveni Software | High Privilege Access" HorizontalAlignment="Center" VerticalAlignment="Center" Foreground="#555555"/>

    </Grid>
</Grid>
</Window>
"@

# --- Load XAML ---
$reader = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml))
$window = [System.Windows.Markup.XamlReader]::Load($reader)

# --- Get Controls ---
$lblGmail = $window.FindName("lblGmailStatus")
$btnGmailEn = $window.FindName("btnGmailEnable")
$btnGmailDis = $window.FindName("btnGmailDisable")

$btnRamTest = $window.FindName("btnRamTest")
$btnRamInstall = $window.FindName("btnRamInstall")
$btnRamRemove = $window.FindName("btnRamRemove")

$lblPort = $window.FindName("lblPortStatus")
$btnPortEn = $window.FindName("btnPortAllow")
$btnPortDis = $window.FindName("btnPortRemove")

$lblCleanup = $window.FindName("lblCleanupStatus")
$btnCleanupEn = $window.FindName("btnCleanupInstall")
$btnCleanupDis = $window.FindName("btnCleanupRemove")

$lblRemote = $window.FindName("lblRemoteStatus")
$btnRemoteEn = $window.FindName("btnRemoteSecure")
$btnRemoteDis = $window.FindName("btnRemoteRevert")

$lblUsb = $window.FindName("lblUsbStatus")
$lblMon = $window.FindName("lblMonitorStatus")
$btnScan = $window.FindName("btnScanReport")
$btnUsbLock = $window.FindName("btnUsbLock")
$btnUsbUnlock = $window.FindName("btnUsbUnlock")
$btnMonToggle = $window.FindName("btnMonitorToggle")

# --- Logic Binding ---

function Update-UI {
    if (Get-GmailStatus) { 
        $lblGmail.Text = "ACTIVE"; $lblGmail.Foreground = "LightGreen" 
    }
    else { 
        $lblGmail.Text = "INACTIVE"; $lblGmail.Foreground = "Red" 
    }

    if (Get-Port3002Status) {
        $lblPort.Text = "ACTIVE"; $lblPort.Foreground = "LightGreen"
    }
    else {
        $lblPort.Text = "INACTIVE"; $lblPort.Foreground = "Red"
    }

    if (Get-CleanupStatus) {
        $lblCleanup.Text = "INSTALLED"; $lblCleanup.Foreground = "LightGreen"
    }
    else {
        $lblCleanup.Text = "NOT INSTALLED"; $lblCleanup.Foreground = "Gray"
    }

    if (Get-RemoteSecStatus) {
        $lblRemote.Text = "SECURE"; $lblRemote.Foreground = "LightGreen"
    }
    else {
        $lblRemote.Text = "Risk"; $lblRemote.Foreground = "Gray"
    }
    
    # HG Status
    $us = Get-HG_UsbStatus
    $lblUsb.Text = $us
    if ($us -match "BLOCKED") { $lblUsb.Foreground = "LightGreen" } 
    elseif ($us -match "ALLOWED") { $lblUsb.Foreground = "Yellow" }
    else { $lblUsb.Foreground = "Red" }
    
    if (Get-HG_MonitorStatus) {
        $lblMon.Text = "ON"; $lblMon.Foreground = "LightGreen"
        $btnMonToggle.Content = "Remove Mon"
        $btnMonToggle.Background = "#C93C37"
    }
    else {
        $lblMon.Text = "OFF"; $lblMon.Foreground = "Gray"
        $btnMonToggle.Content = "Install Mon"
        $btnMonToggle.Background = "#E0A800"
    }
}

# Gmail Events
$btnGmailEn.Add_Click({ Enable-GmailRestriction; [System.Windows.MessageBox]::Show("Gmail Restriction Enabled!"); Update-UI })
$btnGmailDis.Add_Click({ Disable-GmailRestriction; [System.Windows.MessageBox]::Show("Gmail Restriction Removed!"); Update-UI })

# RAM Optimizer Event
# RAM Optimizer Events

# 1. TEST (Run Visible)
$btnRamTest.Add_Click({
        try {
            $tempScript = Join-Path $env:TEMP "Global-Optimize-Test.ps1"
            $Script_Test_Global | Out-File -FilePath $tempScript -Encoding UTF8 -Force
            Start-Process powershell.exe -ArgumentList "-NoExit -ExecutionPolicy Bypass -File `"$tempScript`""
            [System.Windows.MessageBox]::Show("Test Mode Started in new window.")
        }
        catch {
            [System.Windows.MessageBox]::Show("Error launching Test: $_")
        }
    })

# 2. INSTALL (Silent Background)
$btnRamInstall.Add_Click({
        try {
            $InstallDir = "C:\GlobalRamOptimization"
            if (-not (Test-Path $InstallDir)) { New-Item -Path $InstallDir -ItemType Directory -Force | Out-Null }
        
            $GlobalScript = "$InstallDir\Global-Optimizer.ps1"
            $Script_Perm_Global | Out-File -FilePath $GlobalScript -Encoding UTF8 -Force
        
            # Register Task
            $TaskName = "GlobalRamOptimizer"
            Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
        
            $Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-WindowStyle Hidden -ExecutionPolicy Bypass -File `"$GlobalScript`""
            $Trigger = New-ScheduledTaskTrigger -AtLogon
            $User = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
            $Principal = New-ScheduledTaskPrincipal -UserId $User -LogonType Interactive -RunLevel Highest
            $Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)
        
            Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Principal $Principal -Settings $Settings -Force | Out-Null
            Start-ScheduledTask -TaskName $TaskName
        
            [System.Windows.MessageBox]::Show("Global Optimizer Installed & Started!")
        }
        catch {
            [System.Windows.MessageBox]::Show("Error installing: $_")
        }
    })

# 3. REMOVE
$btnRamRemove.Add_Click({
        try {
            # Stop Processes
            Get-WmiObject Win32_Process | Where-Object { $_.CommandLine -match "Global-Optimizer|Global-Optimize-Test" } | ForEach-Object { 
                Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue 
            }
        
            # Remove Task
            Unregister-ScheduledTask -TaskName "GlobalRamOptimizer" -Confirm:$false -ErrorAction SilentlyContinue
            
            # Remove Folder
            Remove-Item "C:\GlobalRamOptimization" -Recurse -Force -ErrorAction SilentlyContinue
            [System.Windows.MessageBox]::Show("Global Optimizer Removed.")
        }
        catch {
            [System.Windows.MessageBox]::Show("Error removing: $_")
        }
        Update-UI
    })
    
# Port 3002 Events
$btnPortEn.Add_Click({ Enable-Port3002; Update-UI })
$btnPortDis.Add_Click({ Disable-Port3002; Update-UI })

# Cleanup Events
$btnCleanupEn.Add_Click({ Install-Cleanup; Update-UI })
$btnCleanupDis.Add_Click({ Remove-Cleanup; Update-UI })

# Remote Security Events
$btnRemoteEn.Add_Click({ Enable-RemoteSecurity; [System.Windows.MessageBox]::Show("Confirmed: RDP Clipboard Blocked."); Update-UI })
$btnRemoteDis.Add_Click({ Disable-RemoteSecurity; [System.Windows.MessageBox]::Show("Reverted: RDP Clipboard Allowed."); Update-UI })

# Hardware Guardian Events
$btnScan.Add_Click({ 
        Generate-HG_Report
        if (Test-Path $HG_ReportFile) { Invoke-Item $HG_ReportFile }
    })

$btnUsbLock.Add_Click({ Set-HG_UsbBlock -Block $true; Update-UI })
$btnUsbUnlock.Add_Click({ Set-HG_UsbBlock -Block $false; Update-UI })

$btnMonToggle.Add_Click({
        if ($btnMonToggle.Content -eq "Install Mon") {
            Install-HG_Task; [System.Windows.MessageBox]::Show("Hardware Monitor Installed.");
        }
        else {
            Remove-HG_Task; [System.Windows.MessageBox]::Show("Hardware Monitor Removed.");
        }
        Update-UI
    })
        







# --- 4. LOAD BACKGROUND IMAGE ---
# --- 4. LOAD BACKGROUND IMAGE ---
$gl_ImgBase64 = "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
"

try {
    if (-not [string]::IsNullOrEmpty($gl_ImgBase64)) {
        $Bytes = [Convert]::FromBase64String($gl_ImgBase64)
        $MemStream = [System.IO.MemoryStream]::new($Bytes)
        
        $Bitmap = New-Object System.Windows.Media.Imaging.BitmapImage
        $Bitmap.BeginInit()
        $Bitmap.StreamSource = $MemStream
        $Bitmap.EndInit()
        
        $window.FindName("imgBg").Source = $Bitmap
        $window.FindName("imgHeader").Source = $Bitmap
        $window.Icon = $Bitmap
    }
}
catch {
    Write-Host "Failed to load background image: $_" -ForegroundColor Red
}

# --- Init ---

try {
    # --- Init ---
    Update-UI

    # --- Show ---
    $window.ShowDialog() | Out-Null
}
catch {
    Write-Host "An error occurred: $_" -ForegroundColor Red
    Write-Host "Stack Trace: $($_.ScriptStackTrace)" -ForegroundColor Red
}
finally {
    Write-Host "`nexecution finished. Press Enter to exit..." -ForegroundColor Yellow
    Read-Host
}

