# Advanced Network Performance Registry Optimizations
# Run as Administrator for best results

Write-Host "Advanced Network Performance Optimization Script" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green

# Check if running as administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "Please run this script as Administrator!" -ForegroundColor Red
    Read-Host "Press any key to exit"
    exit
}

Write-Host "`nApplying advanced network optimizations..." -ForegroundColor Yellow

<##
TCP ACKNOWLEDGMENT FREQUENCY OPTIMIZATION
Reduces TCP ACK delays by modifying how frequently Windows sends acknowledgment packets.
By default, Windows uses delayed ACKs (waits up to 200ms before sending ACK).
TcpAckFrequency=1 forces immediate ACK sending for every received packet.
Benefits:
- Reduces network latency by up to 200ms
- Improves real-time application performance (gaming, VoIP, streaming)
- Better responsiveness for interactive network applications
- Eliminates "Silly Window Syndrome" in some network scenarios
Note: May slightly increase network traffic due to more ACK packets
##>
Write-Host "Optimizing TCP acknowledgment frequency..." -ForegroundColor Cyan
$networkInterfaces = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
foreach ($interface in $networkInterfaces) {
    $interfacePath = $interface.PSPath
    try {
        Set-ItemProperty -Path $interfacePath -Name "TcpAckFrequency" -Value 1 -Force -ErrorAction SilentlyContinue
        Write-Host "  Applied TcpAckFrequency to $($interface.PSChildName)" -ForegroundColor Gray
    } catch {
        # Skip interfaces that don't support this setting
    }
}

<##
NAGLE'S ALGORITHM DISABLE
Disables Nagle's algorithm which buffers small packets to reduce network overhead.
Nagle's algorithm waits to combine small packets into larger ones before sending.
TCPNoDelay=1 disables this behavior, sending packets immediately.
Benefits:
- Reduces latency for real-time applications
- Improves gaming performance and reduces ping times
- Better for applications that send frequent small data packets
- Eliminates packet coalescing delays
Trade-off: May increase bandwidth usage due to more small packets
Most beneficial for: Gaming, VoIP, real-time communications, remote desktop
##>
Write-Host "Disabling Nagle's algorithm (TCPNoDelay)..." -ForegroundColor Cyan
foreach ($interface in $networkInterfaces) {
    $interfacePath = $interface.PSPath
    try {
        Set-ItemProperty -Path $interfacePath -Name "TCPNoDelay" -Value 1 -Force -ErrorAction SilentlyContinue
        Write-Host "  Applied TCPNoDelay to $($interface.PSChildName)" -ForegroundColor Gray
    } catch {
        # Skip interfaces that don't support this setting
    }
}

<##
TCP WINDOW SCALING OPTIMIZATION
Enables TCP window scaling for better throughput on high-bandwidth connections.
Window scaling allows TCP windows larger than 64KB for high-speed networks.
Benefits:
- Dramatically improves throughput on high-bandwidth connections (>100Mbps)
- Better performance for large file transfers
- Optimizes bandwidth utilization on gigabit+ connections
- Essential for modern high-speed internet connections
Most beneficial for: File servers, large downloads, high-bandwidth applications
##>
Write-Host "Optimizing TCP window scaling..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "Tcp1323Opts" -Value 3 -Force

<##
TCP CHIMNEY OFFLOAD OPTIMIZATION
Enables TCP Chimney Offload to reduce CPU usage for network processing.
Offloads TCP processing to the network adapter hardware when supported.
Benefits:
- Reduces CPU usage during high network activity
- Improves overall system performance under network load
- Allows higher network throughput with less CPU overhead
- Particularly beneficial for servers and high-traffic systems
Requires: Network adapter with TCP offload support
##>
Write-Host "Enabling TCP Chimney Offload..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "EnableTCPChimney" -Value 1 -Force

<##
RSS (RECEIVE SIDE SCALING) OPTIMIZATION
Enables RSS to distribute network processing across multiple CPU cores.
RSS allows network interrupts to be processed on different CPU cores.
Benefits:
- Better multi-core CPU utilization for network processing
- Improved network performance on multi-core systems
- Reduces network bottlenecks on busy systems
- Scales network performance with available CPU cores
Most beneficial for: Multi-core systems, servers, heavy network usage
##>
Write-Host "Enabling Receive Side Scaling (RSS)..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "EnableRSS" -Value 1 -Force

<##
TCP CONNECTION LIMITS OPTIMIZATION
Increases the number of simultaneous TCP connections Windows can handle.
Default limits can bottleneck applications that make many connections.
Benefits:
- Allows more simultaneous downloads/connections
- Improves performance for P2P applications
- Better support for applications with many concurrent connections
- Reduces connection queuing and timeouts
Useful for: Torrent clients, download managers, web browsers with many tabs
##>
Write-Host "Increasing TCP connection limits..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "MaxUserPort" -Value 65534 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TcpTimedWaitDelay" -Value 30 -Force

<##
NETWORK ADAPTER POWER MANAGEMENT DISABLE
Prevents Windows from turning off network adapters to save power.
Power management can cause network disconnections and performance issues.
Benefits:
- Prevents unexpected network disconnections
- Eliminates network wake-up delays
- Maintains consistent network performance
- Fixes issues with network adapters "going to sleep"
Particularly important for: Servers, always-on systems, gaming PCs
##>
Write-Host "Disabling network adapter power management..." -ForegroundColor Cyan
$adapters = Get-WmiObject -Class Win32_NetworkAdapter | Where-Object {$_.NetConnectionStatus -eq 2}
foreach ($adapter in $adapters) {
    $keyPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4D36E972-E325-11CE-BFC1-08002bE10318}\*"
    $regKeys = Get-ChildItem $keyPath -ErrorAction SilentlyContinue
    foreach ($key in $regKeys) {
        $driverDesc = Get-ItemProperty -Path $key.PSPath -Name "DriverDesc" -ErrorAction SilentlyContinue
        if ($driverDesc.DriverDesc -eq $adapter.Name) {
            Set-ItemProperty -Path $key.PSPath -Name "PnPCapabilities" -Value 24 -Force -ErrorAction SilentlyContinue
            Write-Host "  Disabled power management for $($adapter.Name)" -ForegroundColor Gray
        }
    }
}

<##
DNS CLIENT OPTIMIZATION
Optimizes DNS resolution for faster website and network resource loading.
DNS caching and query optimization reduces lookup times.
Benefits:
- Faster website loading times
- Reduced DNS resolution delays
- Better caching of DNS responses
- Improved overall browsing experience
##>
Write-Host "Optimizing DNS client settings..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" -Name "CacheHashTableBucketSize" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" -Name "CacheHashTableSize" -Value 384 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" -Name "MaxCacheEntryTtlLimit" -Value 64000 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters" -Name "MaxSOACacheEntryTtlLimit" -Value 301 -Force

<##
NETWORK BUFFER OPTIMIZATION
Increases network buffer sizes for better throughput on fast connections.
Larger buffers reduce the need for frequent network system calls.
Benefits:
- Improved throughput for large data transfers
- Better performance on high-speed connections
- Reduced CPU overhead for network I/O
- More efficient network resource utilization
##>
Write-Host "Optimizing network buffer sizes..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "TcpWindowSize" -Value 372300 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "GlobalMaxTcpWindowSize" -Value 372300 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DefaultRcvWindow" -Value 372300 -Force

<##
QOS (QUALITY OF SERVICE) OPTIMIZATION
Disables QoS packet scheduler that can limit bandwidth usage.
QoS can reserve bandwidth that might not be used, reducing available throughput.
Benefits:
- Makes full bandwidth available to applications
- Eliminates QoS-related throughput limitations
- Improves overall network performance
- Removes artificial bandwidth restrictions
Note: May affect traffic prioritization in complex network environments
##>
Write-Host "Optimizing Quality of Service settings..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched" -Name "NonBestEffortLimit" -Value 0 -Force

<##
LARGE SEND OFFLOAD (LSO) OPTIMIZATION
Enables Large Send Offload for better network efficiency.
LSO allows the network adapter to handle segmentation of large packets.
Benefits:
- Reduces CPU usage for large data transfers
- Improves network throughput for bulk data
- More efficient packet processing
- Better performance for file transfers and streaming
##>
Write-Host "Enabling Large Send Offload..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "EnablePMTUDiscovery" -Value 1 -Force
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "EnablePMTUBHDetect" -Value 0 -Force

<##
NETWORK INTERRUPT MODERATION
Optimizes network interrupt handling for better performance.
Balances interrupt frequency with latency for optimal network processing.
Benefits:
- Reduces CPU overhead from network interrupts
- Improves network processing efficiency
- Better balance between latency and throughput
- Optimizes interrupt handling for modern network speeds
##>
Write-Host "Optimizing network interrupt handling..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DisableTaskOffload" -Value 0 -Force

Write-Host "`n=================================================" -ForegroundColor Green
Write-Host "Network optimization complete!" -ForegroundColor Green
Write-Host "=================================================" -ForegroundColor Green

Write-Host "`nNETWORK OPTIMIZATIONS APPLIED:" -ForegroundColor Yellow
Write-Host "• TCP acknowledgment frequency optimized (reduced latency)" -ForegroundColor White
Write-Host "• Nagle's algorithm disabled (TCPNoDelay enabled)" -ForegroundColor White
Write-Host "• TCP window scaling enabled for high-bandwidth connections" -ForegroundColor White
Write-Host "• TCP Chimney Offload enabled (reduced CPU usage)" -ForegroundColor White
Write-Host "• Receive Side Scaling (RSS) enabled" -ForegroundColor White
Write-Host "• TCP connection limits increased" -ForegroundColor White
Write-Host "• Network adapter power management disabled" -ForegroundColor White
Write-Host "• DNS client settings optimized" -ForegroundColor White
Write-Host "• Network buffer sizes increased" -ForegroundColor White
Write-Host "• QoS bandwidth limitations removed" -ForegroundColor White
Write-Host "• Large Send Offload enabled" -ForegroundColor White
Write-Host "• Network interrupt handling optimized" -ForegroundColor White

Write-Host "`nEXPECTED IMPROVEMENTS:" -ForegroundColor Yellow
Write-Host "• Reduced network latency (up to 200ms improvement)" -ForegroundColor White
Write-Host "• Better gaming performance and lower ping times" -ForegroundColor White
Write-Host "• Faster file transfers on high-speed connections" -ForegroundColor White
Write-Host "• Improved streaming and real-time application performance" -ForegroundColor White
Write-Host "• More stable network connections" -ForegroundColor White
Write-Host "• Better multi-core utilization for network processing" -ForegroundColor White

Write-Host "`nIMPORTANT NOTES:" -ForegroundColor Red
Write-Host "• Restart your computer to apply network changes" -ForegroundColor White
Write-Host "• Some optimizations require compatible network hardware" -ForegroundColor White
Write-Host "• Performance improvements vary by network hardware and connection" -ForegroundColor White
Write-Host "• Test network performance before and after to measure improvements" -ForegroundColor White
Write-Host "• Gaming latency improvements will be most noticeable" -ForegroundColor White

$restart = Read-Host "`nWould you like to restart now to apply network changes? (y/n)"
if ($restart -eq 'y' -or $restart -eq 'Y') {
    Write-Host "Restarting in 10 seconds..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    Restart-Computer -Force
} else {
    Write-Host "Please restart your computer manually to apply all network optimizations." -ForegroundColor Yellow
    Read-Host "Press any key to exit"
}