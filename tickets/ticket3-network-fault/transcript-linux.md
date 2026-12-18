# Diagnostic Transcript — Linux (Ubuntu)

**Student:** Akhmetov (paired with onayon077)
**Machine:** `lab01-akhmetov` (Ubuntu VirtualBox guest)

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `ip addr \| tee ~/t3-evidence/01-addr.txt` | Adapter `enp0s3` is UP with a valid IP in `10.0.2.x` | `enp0s3` is `state UP`, IP `10.0.2.15/24` ([01-addr.txt](evidence/01-addr.txt)) | Layers 1 and 2 are fine; interface is up and DHCP assigned an address. |
| `ip route \| tee ~/t3-evidence/02-route.txt` | Default route via `10.0.2.2` | `default via 10.0.2.2 dev enp0s3` ([02-route.txt](evidence/02-route.txt)) | Routing table is intact. |
| `ping -c 4 8.8.8.8 \| tee ~/t3-evidence/03-ping-ip.txt` | 4 replies, 0% packet loss | `4 packets transmitted, 4 received, 0% packet loss` ([03-ping-ip.txt](evidence/03-ping-ip.txt)) | External IP connectivity works; gateway and routing are fine. Problem is likely DNS or filtering. |
| `ping -c 4 google.com \| tee ~/t3-evidence/04-ping-dns.txt` | 4 replies, 0% packet loss | `ping: google.com: Temporary failure in name resolution` (0 bytes in [04-ping-dns.txt](evidence/04-ping-dns.txt) because error went to stderr) | Confirmed: DNS name resolution is broken, not internet routing. |
| `cat /etc/resolv.conf \| tee ~/t3-evidence/05-resolv.txt` | Valid upstream DNS or systemd-resolved stub | Standard stub: `nameserver 127.0.0.53` ([05-resolv.txt](evidence/05-resolv.txt)) | Dead end: `/etc/resolv.conf` looks normal, so the wrong DNS must be set somewhere else (hosts, firewall, or netplan). |
| `cat /etc/hosts \| tee ~/t3-evidence/06-hosts.txt` | Only localhost entries | Clean file, no overrides for `google.com` ([06-hosts.txt](evidence/06-hosts.txt)) | Dead end: `/etc/hosts` is not overriding names. |
| `sudo ufw status numbered \| tee ~/t3-evidence/07-ufw.txt` | No blocking rules for DNS/outbound | `Status: inactive` ([07-ufw.txt](evidence/07-ufw.txt)) | Dead end: Firewall is disabled, so nothing is blocked by `ufw`. |
| `sudo nano /etc/netplan/50-cloud-init.yaml` | Valid DNS configuration | Found `use-dns: false` and `addresses: [10.255.255.53]` | **Root cause found:** netplan disabled DHCP DNS and pointed to an unreachable DNS address (`10.255.255.53`). |
| Edited `50-cloud-init.yaml` -> `use-dns: true`, `addresses: [8.8.8.8, 1.1.1.1]` and ran `sudo netplan apply` | No errors, DNS config updated | Applied cleanly with no errors | Permanent fix applied to the source configuration file. |
| `sudo reboot` | VM restarts cleanly | VM rebooted | Ready to verify persistence across reboot. |
| `ping -c 4 8.8.8.8 \| tee ~/t3-evidence/08-after-ip.txt` | 4 replies, 0% packet loss | `4 packets transmitted, 4 received, 0% packet loss` ([08-after-ip.txt](evidence/08-after-ip.txt)) | Internet IP reachability still works after reboot. |
| `ping -c 4 google.com \| tee ~/t3-evidence/09-after-dns.txt` | 4 replies, 0% packet loss | `4 packets transmitted, 4 received, 0% packet loss` ([09-after-dns.txt](evidence/09-after-dns.txt)) | **Fixed:** DNS resolution works and survives a reboot. |
