# Ticket 3 — The intern cannot see the shared folder

**Course:** Operating System Architecture  
**Date:** 18 December 2026

## Team members

| Student | Responsibility |
|---|---|
| Nuraly Kuspek | Windows 11 diagnostics and repair |
| Akhmetov Alzhan | Ubuntu diagnostics and repair |

## 1. What was asked

**From:** Madina S. (Accounts)  
**Subject:** Internet not working on the new machines

> The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting.

## 2. What was actually needed

The request looked like an internet connection problem. However, Madina's computer was working normally, so we suspected that the problem was in the network configuration of the two new computers.

Our task was to identify the actual cause, repair both machines and make sure the changes survived a restart.

### Missing information

| Missing information | Question for Madina | Our assumption |
|---|---|---|
| Shared folder address | What is the full address of the shared folder? | Internet access and DNS resolution are the main verification targets. |
| Error message | What error appears when you open the folder? | The problem could be related to DNS, routing or firewall settings. |
| Recent changes | Did anyone change the computer settings after Friday? | A network configuration was changed. |
| Other services | Do other websites and network services work? | We need to test connectivity by both IP address and domain name. |

The statement that the internet was broken was not completely correct. Both machines could reach external IP addresses, but they could not resolve domain names.

## 3. What I did

### Windows 11 — Nuraly Kuspek

I started by checking the network adapter, IP address and default gateway. The adapter was enabled, and both the gateway and external IP addresses were reachable.

However, nslookup failed because the Ethernet adapter had an incorrect static DNS server: 10.255.255.53.

I temporarily changed the DNS server to 8.8.8.8 and confirmed that name resolution worked.

For the permanent fix, I restored automatic DNS configuration through DHCP. Windows received 192.168.0.1 as its DNS server.

After restarting Windows, I verified the gateway, external connectivity and DNS resolution. All ping tests passed with 0% packet loss.

[Windows diagnostic transcript](transcript-windows.md)

### Ubuntu — Akhmetov Alzhan

The Linux investigation showed that the network interface and default route were working. The machine could reach 8.8.8.8, but domain name resolution failed.

The incorrect DNS configuration was found in /etc/netplan/50-cloud-init.yaml. Automatic DNS was disabled, and the system was using the unreachable DNS server 10.255.255.53.

The Netplan configuration was corrected by enabling DHCP DNS and configuring working DNS addresses, 8.8.8.8 and 1.1.1.1.

The changes were applied using sudo netplan apply, and the machine was restarted.

After the restart, google.com resolved successfully and returned four ping replies with 0% packet loss. The external IP test returned three out of four replies, showing that external connectivity worked, although there was 25% packet loss during that test.

A separate temporary repair was not documented in the Linux transcript.

[Linux diagnostic transcript](transcript-linux.md)

### Shell comparison

Bash was convenient for saving diagnostic results with tee and inspecting configuration files. However, error output needs to be redirected separately or combined with standard output.

On Windows, netsh was useful because it displayed whether DNS was configured manually or through DHCP. PowerShell was used during diagnosis, and CMD was used to save the final verification results.

### Final results

| Test | Windows 11 | Ubuntu |
|---|---|---|
| Network adapter | Working | Working |
| Internet by IP | 0% packet loss | 25% packet loss in the after-reboot test |
| Domain name resolution | Working | Working |
| Ping google.com after reboot | 0% packet loss | 0% packet loss |
| DNS fix survived restart | Yes | Yes |

The shared folder was not tested separately because its actual address was not provided.

## 4. Evidence

### Windows evidence

| File | Description |
|---|---|
| [windows-before-fault.txt](evidence/windows-before-fault.txt) | Working network before fault injection |
| [windows-fault.txt](evidence/windows-fault.txt) | Network diagnostics and incorrect DNS configuration |
| [windows-temporary-fix.txt](evidence/windows-temporary-fix.txt) | Successful DNS test using a temporary DNS server |
| [windows-after-reboot.txt](evidence/windows-after-reboot.txt) | Successful network verification after restarting Windows |

### Linux evidence

| File | Description |
|---|---|
| [linux-before-fault.txt](evidence/linux-before-fault.txt) | Network baseline before fault injection |
| [01-addr.txt](evidence/01-addr.txt) | Network interface and IP address |
| [02-route.txt](evidence/02-route.txt) | Routing table |
| [03-ping-ip.txt](evidence/03-ping-ip.txt) | External IP connectivity |
| [04-ping-dns.txt](evidence/04-ping-dns.txt) | Empty because the DNS error was written to stderr |
| [05-resolv.txt](evidence/05-resolv.txt) | DNS resolver configuration |
| [06-hosts.txt](evidence/06-hosts.txt) | Local hosts configuration |
| [07-ufw.txt](evidence/07-ufw.txt) | Firewall status |
| [08-after-ip.txt](evidence/08-after-ip.txt) | External IP test after reboot, with 25% packet loss |
| [09-after-dns.txt](evidence/09-after-dns.txt) | Successful DNS and connectivity test after reboot |

[Explanation for Madina](explanation.md)

## 5. What I would do differently

Next time, we would check the network adapter, IP address, routing and DNS in the same systematic order.

On Windows, copying several commands into CMD at once caused an error because the commands were joined together. Running each command separately solved this problem.

On Ubuntu, checking resolv.conf and the hosts file did not reveal the root cause. We would check the active DNS settings and Netplan configuration earlier.

We would also capture both standard output and error output, document the temporary repair separately, and repeat connectivity tests when packet loss occurs.

This ticket taught us that working IP connectivity does not always mean that DNS is working.