# Windows 11 — Network Diagnostic Transcript

**Student:** Nuraly Kuspek  
**Date:** 18 December 2026  
**Operating System:** Windows 11  
**Shell:** Windows PowerShell 5.1 and CMD

## 1. Before the fault

Before the fault was introduced, I checked internet connectivity and DNS resolution. Both ping tests completed with 0% packet loss.

I created a VirtualBox snapshot named `before-ticket3`.

[Baseline evidence](evidence/windows-before-fault.txt)

## 2. Diagnostic transcript

| Command | Expected | Got | Concluded |
|---|---|---|---|
| `netsh interface show interface` | Ethernet enabled and connected | Enabled, Connected | The network adapter was working. |
| `ipconfig /all` | Valid IP address, gateway and DNS server | IP: 10.0.2.15, gateway: 10.0.2.1, DNS: 10.255.255.53 | The IP configuration looked normal, but the DNS address was suspicious. |
| `ping 10.0.2.1` | Reply from the gateway | 4/4 replies, 0% packet loss | The gateway was reachable. |
| `ping 8.8.8.8` | Reply from an external IP | 4/4 replies, 0% packet loss, average 107 ms | Internet connectivity by IP was working. |
| `nslookup google.com` | Return IP addresses | DNS request timed out | Name resolution was not working. |
| `nslookup google.com 8.8.8.8` | Return IP addresses using another DNS server | Google IP addresses returned | The configured DNS server was the problem. |
| `netsh interface ipv4 show dnsservers` | View the DNS configuration | Statically configured DNS: 10.255.255.53 | An incorrect DNS server was manually configured. |

I repeated the diagnostic commands and saved their output in [windows-fault.txt](evidence/windows-fault.txt).

## 3. Temporary fix

| Command | Expected | Got | Concluded |
|---|---|---|---|
| `netsh interface ipv4 set dnsservers name="Ethernet" source=static address=8.8.8.8` | Change the DNS server | Command completed without an error | A working DNS server was temporarily configured. |
| `ipconfig /flushdns` | Clear the DNS cache | Successfully flushed the DNS Resolver Cache | Old cached DNS information was cleared. |
| `nslookup google.com` | Return Google IP addresses | DNS server 8.8.8.8 returned valid addresses | Changing the DNS server solved the name resolution problem. |

[Temporary fix evidence](evidence/windows-temporary-fix.txt)

## 4. Permanent fix

The root cause was the manually configured DNS server 10.255.255.53, which did not respond to DNS requests.

Instead of keeping a manually configured public DNS server, I restored automatic DNS configuration through DHCP.

| Command | Expected | Got | Concluded |
|---|---|---|---|
| `netsh interface ipv4 set dnsservers name="Ethernet" source=dhcp` | Enable automatic DNS configuration | DNS configuration changed to DHCP | The incorrect static DNS setting was removed. |
| `ipconfig /flushdns` | Clear the DNS cache | Successfully flushed | The DNS cache was cleared again. |
| `netsh interface ipv4 show dnsservers` | DNS server configured through DHCP | 192.168.0.1 | Windows received a working DNS server automatically. |
| `nslookup google.com` | Successful name resolution | Google IPv4 and IPv6 addresses returned | DNS was working. |
| `ping google.com` | Successful replies | 4/4 replies, 0% packet loss, average 96 ms | Internet connectivity by domain name was restored. |
| `Restart-Computer` | Restart Windows | Windows restarted | I could now check whether the fix survived a restart. |

## 5. After-reboot verification

| Command | Expected | Got | Concluded |
|---|---|---|---|
| `netsh interface ipv4 show dnsserversnetsh interface ipv4 show dnsservers` | Display DNS configuration | Command not found | I accidentally pasted the command twice. This was a typing error, not a network fault. |
| `ping 10.0.2.1` | Gateway reachable | 4/4 replies, 0% packet loss | The gateway was working after the restart. |
| `ping 8.8.8.8` | Internet reachable | 4/4 replies, 0% packet loss, average 94 ms | Internet connectivity was working. |
| `nslookup google.com` | Successful DNS resolution | DNS server 192.168.0.1 returned Google IP addresses | DNS was still working after the restart. |
| `ping google.com` | Successful replies | 4/4 replies, 0% packet loss, average 99 ms | Internet access by domain name was restored. |
| `cmd` | Open Command Prompt | CMD opened | I switched to CMD to save the final evidence. |
| Pasted multiple commands into one CMD block | Save verification results | Commands were joined together and produced an error | I needed to execute each command separately. |
| `type "%USERPROFILE%\Desktop\windows-after-reboot.txt"` | Display saved results | Command not found error in the file | The evidence file needed to be recreated. |
| `netsh interface ipv4 show dnsservers` | DNS configured through DHCP | 192.168.0.1 | Automatic DNS configuration survived the reboot. |
| `ipconfig /all` | Valid network configuration | IP: 10.0.2.15, gateway: 10.0.2.1, DHCP enabled | The network configuration was correct. |
| `ping 10.0.2.1` | Gateway reachable | 4/4 replies, 0% packet loss | The local network was working. |
| `ping 8.8.8.8` | Internet reachable | 4/4 replies, 0% packet loss, average 118 ms | External connectivity was working. |
| `nslookup google.com` | Return IP addresses | Valid IPv4 and IPv6 addresses returned | DNS resolution was successful. |
| `ping google.com` | Successful replies | 4/4 replies, 0% packet loss, average 108 ms | Internet access by domain name was working. |
| `type "%USERPROFILE%\Desktop\windows-after-reboot.txt"` | Display saved command output | Network configuration and successful test results displayed | The final evidence was saved correctly. |

[After-reboot evidence](evidence/windows-after-reboot.txt)

## 6. Conclusion

The problem was an incorrect static DNS server. I identified it by checking the network adapter, IP configuration, gateway, external connectivity and DNS resolution.

I first tested a working DNS server and then restored automatic DNS configuration through DHCP. After restarting Windows, all connectivity and DNS tests passed successfully.

No firewall settings or VirtualBox network settings were changed. The snapshot was not restored.

The shared folder was not tested separately because no specific server or folder address was provided.