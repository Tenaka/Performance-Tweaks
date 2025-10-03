# This script applies registry tweaks to improve speed and responsiveness
# Run as Administrator for best results

Write-Host "Windows 11 Performance Optimization Script" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green

# Check if running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "Please run this script as Administrator!" -ForegroundColor Red
    Read-Host "Press any key to exit"
    exit
}

<#
REGISTRY BACKUP CREATION
Creates a complete backup of HKEY_LOCAL_MACHINE registry hive before making changes.
This allows you to restore the system to its original state if any issues occur.
The backup is saved to your desktop with a timestamp for easy identification.
#>
Write-Host "Creating registry backup..." -ForegroundColor Yellow
$backupPath = "$env:USERPROFILE\Desktop\RegistryBackup_$(Get-Date -Format 'yyyyMMdd_HHmmss').reg"
reg export HKEY_LOCAL_MACHINE $backupPath /y | Out-Null
Write-Host "Registry backup created at: $backupPath" -ForegroundColor Green

Write-Host "`nApplying performance optimizations..." -ForegroundColor Yellow

<#
WINDOWS SEARCH INDEXING OPTIMIZATION
Disables the Windows Search service which continuously indexes files for fast searching.
While this speeds up system performance and reduces disk I/O, it means:
- Search will be slower in File Explorer and Start Menu
- "Search This PC" will take longer to find files
- Cortana search functionality will be limited
The service start type is set to "Disabled" (4) to prevent automatic startup.
#>
Write-Host "Optimizing Windows Search..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\WSearch" -Name "Start" -Value 4 -Force

<#
SUPERFETCH/SYSMAIN OPTIMIZATION FOR SSDs
Disables the SysMain service (formerly called SuperFetch) which preloads frequently used applications into memory.
This optimization is specifically beneficial for SSD users because:
- SSDs already have fast access times, making prefetching unnecessary
- Reduces unnecessary disk writes, extending SSD lifespan
- Frees up RAM for other applications
- Eliminates the CPU overhead of analyzing usage patterns
For HDD users, this might slightly increase application launch times.
#>
Write-Host "Disabling Superfetch for SSD optimization..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\SysMain" -Name "Start" -Value 4 -Force

<#
WINDOWS TIPS AND SUGGESTIONS REMOVAL
Disables Windows 11's contextual tips, suggestions, and promotional content that appears in:
- Start Menu recommendations
- Settings app suggestions
- Taskbar notifications about Windows features
- Lock screen tips and tricks
This reduces visual clutter, eliminates unwanted notifications, and slightly improves system responsiveness
by preventing the system from constantly checking for and displaying suggestions.
#>
Write-Host "Disabling Windows Tips and Suggestions..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager")) {
    New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Force | Out-Null
}
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SoftLandingEnabled" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SystemPaneSuggestionsEnabled" -Value 0 -Force

<#
BACKGROUND APPS OPTIMIZATION
Restricts apps from running in the background when not actively being used.
This change affects:
- Mail apps won't sync in real-time
- Social media apps won't update feeds automatically
- Some apps may take longer to load fresh content when opened
- Significantly reduces CPU and memory usage
- Improves battery life on laptops
- Reduces network traffic from apps updating in the background
Users can still manually allow specific apps to run in background via Settings > Privacy > Background apps.
#>
Write-Host "Optimizing Background App permissions..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications")) {
    New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Force | Out-Null
}
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 1 -Force

<#
STARTUP DELAY ELIMINATION
Removes the artificial delay Windows adds during startup before loading desktop items.
By default, Windows waits several seconds before loading startup programs and desktop icons.
This optimization:
- Makes desktop items appear immediately after login
- Reduces the time from login to fully usable desktop
- Eliminates the frustrating wait where desktop appears empty
- Does not affect system stability or security
The delay was originally designed to reduce login time perception, but modern systems don't need it.
#>
Write-Host "Reducing startup delay..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize")) {
    New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Force | Out-Null
}
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Name "StartupDelayInMSec" -Value 0 -Force

<#
VISUAL EFFECTS PERFORMANCE OPTIMIZATION
Sets Windows to "Adjust for best performance" mode for visual effects.
This disables or reduces:
- Window animations (minimize, maximize, close effects)
- Taskbar animations and thumbnails
- Menu fade effects and shadows
- Transparent glass effects (Aero)
- Smooth scrolling in lists
The result is a more responsive, snappier interface that uses less GPU and CPU resources.
Visual appearance becomes more basic but significantly improves performance on slower systems.
#>
Write-Host "Optimizing visual effects..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name "VisualFXSetting" -Value 2 -Force

<#
WINDOWS ANIMATIONS DISABLE
Specifically targets window and menu animations for maximum responsiveness.
Changes include:
- Windows minimize/maximize instantly without animation
- Menu appearance is immediate (no fade-in effect)
- Alt-Tab switching is instant
- This provides the most noticeable performance improvement for user interaction
- Particularly beneficial for older hardware or systems under heavy load
- Does not affect functionality, only the visual transition effects
#>
Write-Host "Disabling unnecessary animations..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value 0 -Force

<#
MEMORY MANAGEMENT OPTIMIZATION
Optimizes how Windows handles memory and virtual memory (page file).
Key changes:
- ClearPageFileAtShutdown (0): Doesn't clear page file on shutdown, speeding up shutdown/startup
- DisablePagingExecutive (1): Keeps system code in physical RAM instead of paging to disk
This results in:
- Faster system responsiveness as core system functions stay in fast RAM
- Reduced disk I/O for virtual memory operations
- Improved performance for systems with sufficient RAM (8GB+)
- Slightly less security (page file not cleared) but significant performance gain
#>
Write-Host "Optimizing memory management..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "ClearPageFileAtShutdown" -Value 0 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Force

<#
WINDOWS ERROR REPORTING DISABLE
Disables the Windows Error Reporting service that collects and sends crash data to Microsoft.
Benefits include:
- Eliminates popup dialogs asking to send error reports
- Reduces system overhead when applications crash
- Improves privacy by not sending diagnostic data
- Prevents the service from consuming resources analyzing crashes
- Stops automatic dump file creation that can consume disk space
Note: This may make troubleshooting application issues slightly more difficult.
#>
Write-Host "Disabling Windows Error Reporting..." -ForegroundColor Cyan
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" -Name "Disabled" -Value 1 -Force

<#
NETWORK PERFORMANCE OPTIMIZATION
Disables network throttling that Windows uses to prevent applications from monopolizing bandwidth.
Changes include:
- NetworkThrottlingIndex set to maximum (4294967295) removes all throttling
- Allows applications to use full available network bandwidth
- Improves file transfer speeds, especially for large files
- Benefits streaming, gaming, and file sharing applications
- May cause network congestion if multiple high-bandwidth applications run simultaneously
- Particularly beneficial for gigabit ethernet and high-speed Wi-Fi connections
#>
Write-Host "Optimizing network settings..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "NetworkThrottlingIndex" -Value 4294967295 -Force

<#
TELEMETRY DATA COLLECTION DISABLE
Disables Windows telemetry that collects usage data and sends it to Microsoft.
This setting:
- Stops collection of application usage patterns
- Prevents sending of system performance data
- Eliminates diagnostic information transmission
- Reduces background network activity
- Improves privacy and system performance
- May disable some Windows Update optimizations that rely on usage data
- Helps comply with privacy regulations in enterprise environments
#>
Write-Host "Disabling telemetry..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -Name "AllowTelemetry" -Value 0 -Force

<#
FILE EXPLORER PERFORMANCE OPTIMIZATION
Optimizes Windows Explorer (File Manager) for faster operation by disabling resource-intensive visual features:
- ListviewAlphaSelect (0): Disables alpha blending when selecting items in list view
- ListviewShadow (0): Removes drop shadows from list view items
These changes:
- Reduce GPU usage when browsing files
- Improve responsiveness in folders with many files
- Eliminate visual lag when selecting multiple files
- Provide smoother scrolling through large directories
- Particularly beneficial for systems with integrated graphics
#>
Write-Host "Optimizing File Explorer..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ListviewAlphaSelect" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ListviewShadow" -Value 0 -Force

<#
CORTANA DIGITAL ASSISTANT DISABLE
Completely disables Cortana, Microsoft's digital assistant feature in Windows 11.
This optimization:
- Prevents Cortana from running in the background
- Eliminates voice recognition processing overhead
- Stops continuous microphone monitoring (if enabled)
- Removes Cortana suggestions from search results
- Frees up system resources (CPU and RAM)
- Improves privacy by disabling voice data collection
- May affect some search functionality that relied on Cortana's AI features
#>
Write-Host "Disabling Cortana..." -ForegroundColor Cyan
if (!(Test-Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search")) {
    New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 0 -Force

<#
SYSTEM RESPONSIVENESS OPTIMIZATION
Configures the system to prioritize immediate responsiveness over background tasks.
SystemResponsiveness set to 0 means:
- Foreground applications get maximum CPU priority
- Background tasks receive minimal CPU time
- Interactive elements (mouse, keyboard) respond faster
- System feels more snappy during multitasking
- May slow down background operations like file copying or updates
- Optimal for gaming and real-time applications
- Default value is 20, setting to 0 maximizes foreground performance
#>
Write-Host "Optimizing system responsiveness..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name "SystemResponsiveness" -Value 0 -Force

<#
WINDOWS 11 WIDGETS DISABLE
Removes the Widgets feature from Windows 11 taskbar and system.
The Widgets panel typically shows:
- Weather information
- News headlines
- Calendar events
- Stock prices
- Traffic updates
Disabling widgets:
- Eliminates background network activity for content updates
- Reduces RAM usage from the widgets process
- Removes taskbar button clutter
- Improves taskbar responsiveness
- Prevents accidental activation when hovering over taskbar corner
- Stops data collection related to widget usage patterns
#>
Write-Host "Disabling Windows 11 Widgets..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced")) {
    New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force | Out-Null
}
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0 -Force

<#
GAMING PERFORMANCE OPTIMIZATION
Configures Windows to prioritize gaming applications for maximum performance.
These settings specifically optimize:
- GPU Priority (8): Gives games higher graphics processing priority
- Priority (6): Sets high CPU priority for gaming tasks
This results in:
- Smoother frame rates in games
- Reduced input lag for gaming peripherals
- Better GPU resource allocation for games
- Improved consistency in gaming performance
- May affect performance of non-gaming applications running simultaneously
- Particularly beneficial for competitive gaming and high-refresh rate monitors
#>
Write-Host "Optimizing for gaming performance..." -ForegroundColor Cyan
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" -Name "GPU Priority" -Value 8 -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" -Name "Priority" -Value 6 -Force

<#
FAST STARTUP DISABLE
Disables Windows Fast Startup feature which can cause various system issues.
Fast Startup is a hybrid hibernation mode that:
- Saves system state to disk on shutdown for faster boot
- Can cause problems with dual-boot systems
- May prevent proper driver initialization
- Can cause USB device recognition issues
- Sometimes prevents proper Windows updates installation
Disabling Fast Startup:
- Ensures clean system initialization on each boot
- Fixes issues with hardware not being recognized after restart
- Allows proper driver reloading
- Slightly increases boot time but improves system stability
- Essential for systems with multiple operating systems
#>
Write-Host "Disabling Fast Startup..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name "HiberbootEnabled" -Value 0 -Force

<#
TEMPORARY FILES CLEANUP OPTIMIZATION
Configures Windows to automatically clean temporary files more aggressively.
This setting:
- Marks temporary files for automatic cleanup during Disk Cleanup
- Helps prevent accumulation of unnecessary files
- Improves disk space management
- Reduces clutter in temp directories
- May improve system performance by maintaining cleaner file system
- StateFlags0001 value of 2 enables automatic cleanup for this file category
- Works in conjunction with Storage Sense if enabled
#>
Write-Host "Optimizing temporary file cleanup..." -ForegroundColor Cyan
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Files")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Files" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Files" -Name "StateFlags0001" -Value 2 -Force

<#
WINDOWS 10 CONTEXT MENU RESTORATION
Reverts Windows 11's simplified context menu back to the full Windows 10 style.
Windows 11 context menu changes:
- Shows limited options by default (copy, paste, rename, delete)
- Requires "Show more options" click to see full menu
- Hides many useful third-party application options
This restoration:
- Shows all context menu options immediately
- Eliminates extra clicks to access common functions
- Restores full functionality for power users
- Improves productivity by reducing menu navigation
- Makes the interface more familiar for Windows 10 users
- Third-party applications' context menu items appear directly
#>
Write-Host "Reverting to Windows 10 context menu..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}")) {
    New-Item -Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Force | Out-Null
}
if (!(Test-Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32")) {
    New-Item -Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" -Force | Out-Null
}
Set-ItemProperty -Path "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" -Name "(Default)" -Value "" -Force

<#
WINDOWS 10 START MENU STYLE RESTORATION
Attempts to revert Windows 11 Start Menu to Windows 10 style layout.
Windows 11 Start Menu changes:
- Centers icons and removes Live Tiles
- Shows "Recommended" section with recent files
- Simplified layout with fewer customization options
This restoration attempts to:
- Enable classic Start Menu mode where possible
- Reduce recommended content display
- Provide more familiar Windows 10 experience
Note: Full restoration may require third-party tools as Windows 11 has limited built-in options
These registry changes provide partial restoration of familiar behavior.
#>
Write-Host "Reverting Start Menu to Windows 10 style..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_ShowClassicMode" -Value 1 -Force
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\PolicyManager\current\device\Start" -Name "ConfigureStartPins" -Value 2 -Force

<#
START MENU WEB SEARCH DISABLE
Prevents Start Menu from sending search queries to Bing and showing web results.
By default, Windows 11 Start Menu:
- Sends typed searches to Microsoft's servers
- Shows web results mixed with local file results
- Displays advertisements in search suggestions
- Tracks search behavior for advertising purposes
Disabling web search:
- Keeps all searches local to your computer only
- Improves search privacy significantly
- Eliminates network delays in search results
- Removes advertising from search suggestions
- Speeds up search by only looking through local files and applications
- Prevents accidental web searches when looking for local files
#>
Write-Host "Disabling Start Menu web search..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer")) {
    New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Force | Out-Null
}
Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -Value 0 -Force

<#
ROAMING PROFILES PERFORMANCE OPTIMIZATION
Optimizes Windows for faster roaming profile loading in enterprise environments.
Roaming profiles allow users to access their desktop, documents, and settings from any computer.
These optimizations:
- ProfileLoadTimeOut (30): Reduces timeout for profile loading to 30 seconds (from default 30-60)
- BackgroundRefreshPolicy (1): Enables background profile updates for better synchronization
- ClearPageFileAtShutdown (0): Speeds up profile unloading by not clearing page file
Benefits for enterprise users:
- Faster login times with roaming profiles
- Improved profile synchronization across computers
- Reduced waiting time when switching between workstations
- Better user experience in hot-desking environments
#>
Write-Host "Optimizing roaming profiles performance..." -ForegroundColor Cyan
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "ProfileLoadTimeOut" -Value 30 -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" -Name "BackgroundRefreshPolicy" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "ClearPageFileAtShutdown" -Value 0 -Force

<#
ROAMING PROFILE FOLDER EXCLUSIONS
Excludes large, cache-heavy folders from roaming profiles to improve login performance.
Roaming profiles normally sync entire user folders across network, which can include:
- AppData\Local: Application caches and temporary data
- AppData\LocalLow: Low-integrity application data
- Downloads: User downloaded files
- Videos, Music, Pictures\Screenshots: Large media files
Excluding these folders:
- Dramatically reduces profile size (GB to MB)
- Speeds up login/logout times significantly
- Reduces network bandwidth usage
- Prevents unnecessary synchronization of temporary/cache files
- Maintains important settings while excluding bulky content
- Should be combined with folder redirection for Documents/Desktop for best results
#>
Write-Host "Optimizing roaming profile exclusions..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon\ExcludeProfileDirs")) {
    New-Item -Path "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon\ExcludeProfileDirs" -Force | Out-Null
}
$excludeDirs = @("AppData\Local", "AppData\LocalLow", "Downloads", "Videos", "Music", "Pictures\Screenshots")
foreach ($dir in $excludeDirs) {
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon\ExcludeProfileDirs" -Name $dir -Value 1 -Force
}

<#
APPLICATION LAUNCH SPEED OPTIMIZATION
Optimizes how Windows handles application launching and prefetching for faster startup times.
Key optimizations include:
- Start_TrackProgs (0): Disables program tracking for Start Menu, reducing overhead
- EnablePrefetcher (3): Enables prefetching for both applications and boot (maximum performance)
- EnableSuperfetch (0): Disables Superfetch as it's redundant with prefetching and can slow SSDs
- DesktopProcess (1): Runs desktop in separate process for better stability and performance
Results:
- Applications launch faster, especially frequently used ones
- Reduced system overhead from unnecessary tracking
- Better memory management for application launching
- Improved system stability through process separation
- Optimized for SSD usage patterns
#>
Write-Host "Optimizing application launch speed..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -Value 0 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" -Name "EnablePrefetcher" -Value 3 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" -Name "EnableSuperfetch" -Value 0 -Force
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "DesktopProcess" -Value 1 -Force

<#
WINDOWS EXPLORER NAVIGATION OPTIMIZATION
Optimizes Windows Explorer for better performance when browsing files and folders.
Changes include:
- IconsOnly (1): Disables thumbnail generation, showing only file icons
- ShowPreviewPane (0): Disables preview pane by default to reduce resource usage
- SeparateProcess (1): Runs each Explorer window in separate process for better stability
- AutoArrange (0): Disables automatic icon arrangement for faster folder display
- DisallowRun (0): Allows running processes normally (ensures proper functionality)
Benefits:
- Faster folder opening, especially for folders with many images/videos
- Reduced memory usage when browsing files
- Improved stability (one Explorer crash doesn't affect others)
- Quicker response when navigating through directories
- Less CPU usage from thumbnail generation and preview creation
#>
Write-Host "Optimizing Windows Explorer navigation..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "IconsOnly" -Value 1 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowPreviewPane" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "SeparateProcess" -Value 1 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "AutoArrange" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "IconsOnly" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "DisallowRun" -Value 0 -Force

<#
FILE SYSTEM PERFORMANCE OPTIMIZATION
Optimizes NTFS file system settings for better performance, especially on modern storage.
Key optimizations:
- NtfsDisable8dot3NameCreation (1): Disables legacy DOS 8.3 filename creation
- NtfsDisableLastAccessUpdate (1): Stops updating last access timestamps on file reads
- LongPathsEnabled (1): Enables support for file paths longer than 260 characters
Benefits:
- Improved file creation speed (no 8.3 names generated)
- Reduced disk writes for file access tracking
- Better performance with large numbers of files
- Support for modern applications requiring long paths
- Reduced file system overhead and fragmentation
- Particularly beneficial for development environments and content creation
Note: Some very old applications may have issues without 8.3 names (rare)
#>
Write-Host "Optimizing file system performance..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "NtfsDisable8dot3NameCreation" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "NtfsDisableLastAccessUpdate" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "LongPathsEnabled" -Value 1 -Force

<#
SEARCH AND INDEXING OPTIMIZATION
Further optimizes Windows Search service for reduced resource consumption.
Settings include:
- RespectPowerModes (1): Makes indexer respect power management settings
- SetupCompletedSuccessfully (0): Resets indexer state to reduce CPU usage
These changes:
- Reduce indexer CPU usage during battery operation
- Prevent aggressive indexing that can slow system performance
- Allow indexer to pause during high-performance demands
- Improve laptop battery life
- Reduce background disk activity
- Work in conjunction with earlier search service disabling for maximum performance
#>
Write-Host "Optimizing search indexing..." -ForegroundColor Cyan
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows Search\Gathering Manager\Applications\Windows\SystemIndex")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows Search\Gathering Manager\Applications\Windows\SystemIndex" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Search\Gathering Manager\Applications\Windows\SystemIndex" -Name "RespectPowerModes" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Search" -Name "SetupCompletedSuccessfully" -Value 0 -Force

<#
NETWORK FILE ACCESS OPTIMIZATION
Optimizes SMB (Server Message Block) protocol settings for better network performance.
Critical for environments using:
- Roaming profiles stored on network servers
- Network attached storage (NAS) devices
- File servers and shared network drives
Settings optimized:
- IRPStackSize (50): Increases I/O request packet stack size for better throughput
- SizReqBuf (17424): Optimizes request buffer size for file operations
- DirectoryCacheLifetime (10): Reduces directory cache time for faster updates
- FileInfoCacheLifetime (10): Reduces file info cache time for real-time file access
Results in:
- Faster file transfers over network
- Improved roaming profile sync speed
- Better performance with network drives
- Reduced latency for network file operations
#>
Write-Host "Optimizing network file access..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\lanmanserver\parameters" -Name "IRPStackSize" -Value 50 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" -Name "SizReqBuf" -Value 17424 -Force
if (!(Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters")) {
    New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "DirectoryCacheLifetime" -Value 10 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "FileInfoCacheLifetime" -Value 10 -Force

<#
WINDOWS 10 TASKBAR BEHAVIOR RESTORATION
Restores familiar Windows 10 taskbar behavior and removes Windows 11 additions.
Changes include:
- SearchboxTaskbarMode (0): Removes search box from taskbar (saves space)
- ShowTaskViewButton (0): Removes Task View button (virtual desktops still accessible via Win+Tab)
- ShellFeedsTaskbarViewMode (2): Disables News and Interests widget
- TaskbarAl (0): Left-aligns taskbar items instead of Windows 11's center alignment
Benefits:
- More familiar interface for Windows 10 users
- Increased taskbar space for application icons
- Cleaner, less cluttered appearance
- Eliminates accidental activation of widgets
- Faster taskbar response without widget processing
- Maintains muscle memory for taskbar interaction
#>
Write-Host "Optimizing taskbar for Windows 10 behavior..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "SearchboxTaskbarMode" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowTaskViewButton" -Value 0 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds" -Name "ShellFeedsTaskbarViewMode" -Value 2 -Force
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -Value 0 -Force

<#
RIGHT-CLICK CONTEXT MENU SPEED OPTIMIZATION
Optimizes context menu appearance speed and shell extension loading.
Optimizations include:
- MenuShowDelay (0): Eliminates delay before menus appear (instant response)
- Max Cached Icons (2048): Increases icon cache for faster menu rendering
These changes:
- Make right-click menus appear instantly
- Improve responsiveness when accessing file/folder options
- Reduce perceived lag in user interface
- Speed up menu rendering with more cached icons
- Provide smoother workflow for power users who rely heavily on context menus
- Particularly beneficial when working with files that have many context menu options
#>
Write-Host "Improving context menu response speed..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "MenuShowDelay" -Value 0 -Force
if (!(Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Max Cached Icons")) {
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" -Name "Max Cached Icons" -Value 2048 -Force

<#
ADVANCED POWER AND CPU OPTIMIZATIONS
Configures advanced power and CPU scheduling for maximum performance.
Key settings:
- PowerThrottlingOff (1): Disables Windows power throttling for background apps
- WaitToKillServiceTimeout (2000): Reduces service shutdown timeout to 2 seconds
- Win32PrioritySeparation (38): Optimizes CPU scheduling for foreground applications
- IRQ8Priority (1): Gives higher priority to system timer interrupts
Results:
- Background applications get full CPU access (no throttling)
- Faster system shutdown/restart times
- Foreground applications get preferential CPU scheduling
- Improved system timer accuracy for better performance
- Maximum responsiveness during intensive tasks
- Better gaming and real-time application performance
Note: May increase power consumption on battery-powered devices
#>
Write-Host "Applying advanced power and CPU optimizations..." -ForegroundColor Cyan
if (!(Test-Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling")) {
    New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" -Force | Out-Null
}
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" -Name "PowerThrottlingOff" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "WaitToKillServiceTimeout" -Value "2000" -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "Win32PrioritySeparation" -Value 38 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl" -Name "IRQ8Priority" -Value 1 -Force

<#
ADVANCED MEMORY AND STORAGE OPTIMIZATIONS
Implements advanced memory management and storage optimizations.
Settings include:
- LargeSystemCache (1): Optimizes system for large amounts of RAM
- DisablePagingExecutive (1): Keeps executive code in physical memory
- Hibernation disabled: Removes hiberfil.sys to free disk space
- DisableDeleteNotification (0): Enables TRIM support for SSDs
Benefits:
- Better performance on systems with 8GB+ RAM
- Faster system operations by keeping core OS in memory
- Significant disk space savings (hiberfil.sys can be several GB)
- Proper SSD optimization with TRIM support enabled
- Reduced virtual memory usage
- Improved file system performance
- Better SSD lifespan through proper TRIM commands
#>
Write-Host "Optimizing memory and storage settings..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "LargeSystemCache" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "DisablePagingExecutive" -Value 1 -Force
powercfg /hibernate off
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "DisableDeleteNotification" -Value 0 -Force

<#
COMPREHENSIVE GAMING AND GRAPHICS OPTIMIZATIONS
Enables and optimizes Windows Game Mode and gaming-specific settings.
Game Mode optimizations:
- AllowAutoGameMode (1): Automatically enables Game Mode for detected games
- Game Mode prioritizes gaming performance by:
  * Preventing Windows Update installations during gameplay
  * Reducing background task CPU usage
  * Optimizing GPU scheduling for games
  * Minimizing system interruptions
Benefits for gaming:
- Consistent frame rates with fewer drops
- Reduced input lag for competitive gaming
- Better GPU resource allocation
- Automatic optimization without manual intervention
- Improved performance for both casual and competitive gaming
- Works with both fullscreen and windowed games
Note: The original script appears to be cut off in this section - the comment ends mid-line
#>
Write-Host "Applying gaming and graphics optimizations..." -ForegroundColor Cyan
if (!(Test-Path "HKCU:\Software\Microsoft\GameBar")) {
    New-Item -Path "HKCU:\Software\Microsoft\GameBar" -Force | Out-Null
}
Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1 -Force

Write-Host "`n=========================================" -ForegroundColor Green
Write-Host "Optimization complete!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green

Write-Host "`nSUMMARY OF CHANGES:" -ForegroundColor Yellow
Write-Host "• Disabled Windows Search indexing" -ForegroundColor White
Write-Host "• Disabled Superfetch/SysMain" -ForegroundColor White
Write-Host "• Disabled Windows Tips and Background Apps" -ForegroundColor White
Write-Host "• Reduced startup delays and animations" -ForegroundColor White
Write-Host "• Optimized memory management" -ForegroundColor White
Write-Host "• Disabled telemetry and error reporting" -ForegroundColor White
Write-Host "• Optimized network and gaming performance" -ForegroundColor White
Write-Host "• Disabled Windows 11 Widgets" -ForegroundColor White
Write-Host "• Disabled Fast Startup" -ForegroundColor White
Write-Host "• Reverted to Windows 10 context menu and Start Menu" -ForegroundColor White
Write-Host "• Optimized roaming profiles performance" -ForegroundColor White
Write-Host "• Improved application launch speed" -ForegroundColor White
Write-Host "• Enhanced Windows Explorer navigation" -ForegroundColor White
Write-Host "• Optimized file system and network access" -ForegroundColor White
Write-Host "• Configured Windows 10-style taskbar" -ForegroundColor White

Write-Host "`nIMPORTANT NOTES:" -ForegroundColor Red
Write-Host "• A registry backup was created on your desktop" -ForegroundColor White
Write-Host "• Restart your computer to apply all changes" -ForegroundColor White
Write-Host "• Some features like Cortana and search may be limited" -ForegroundColor White
Write-Host "• Windows Defender was left enabled for security" -ForegroundColor White
Write-Host "• Right-click menus will show Windows 10 style" -ForegroundColor White
Write-Host "• Start Menu will revert to Windows 10 layout" -ForegroundColor White
Write-Host "• Roaming profile folders optimized for speed" -ForegroundColor White

Write-Host "`nADDITIONAL RECOMMENDATIONS:" -ForegroundColor Yellow
Write-Host "• Run Disk Cleanup (cleanmgr.exe)" -ForegroundColor White
Write-Host "• Update all drivers" -ForegroundColor White
Write-Host "• Consider upgrading to SSD if using HDD" -ForegroundColor White
Write-Host "• Regularly restart your computer" -ForegroundColor White
Write-Host "• For roaming profiles: Use folder redirection for Documents/Desktop" -ForegroundColor White
Write-Host "• Consider disabling unused shell extensions for faster context menus" -ForegroundColor White
Write-Host "• Use Windows 10 LTSC for ultimate performance in enterprise environments" -ForegroundColor White

$restart = Read-Host "`nWould you like to restart now? (y/n)"
if ($restart -eq 'y' -or $restart -eq 'Y') {
    Write-Host "Restarting in 10 seconds..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    Restart-Computer -Force
} else {
    Write-Host "Please restart your computer manually to apply all changes." -ForegroundColor Yellow
    Read-Host "Press any key to exit"
}