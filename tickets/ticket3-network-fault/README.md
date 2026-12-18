# Ticket 3 — The intern cannot see the shared folder

**Pair:** Akhmetov Alzhan (Linux / Ubuntu) & Kuspek Nuraly (Windows)

## 1. What was asked
> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed
The message said "the internet is broken", which was misleading: on the Ubuntu machine, internet connectivity by IP (`8.8.8.8`) worked fine. The fact that "it was working on Friday" meant a configuration change broke name resolution, and "my machine is fine" confirmed the office network itself was healthy. We needed to inspect both VMs from the bottom up to find and permanently fix the local network misconfiguration so it survives a reboot.

## 3. What I did
- **Linux (`lab01-akhmetov`, by Akhmetov):** See [transcript-linux.md](transcript-linux.md). Checked layers bottom-up: `ip addr` and `ip route` were fine, and `ping 8.8.8.8` succeeded (`0% packet loss`). `ping google.com` failed with `Temporary failure in name resolution`. After ruling out `/etc/resolv.conf`, `/etc/hosts`, and `ufw`, I checked `/etc/netplan/50-cloud-init.yaml` and found the root cause: `use-dns: false` and a non-existent DNS server (`10.255.255.53`). I changed `use-dns` to `true`, set `addresses: [8.8.8.8, 1.1.1.1]`, ran `sudo netplan apply`, rebooted, and verified both `ping 8.8.8.8` and `ping google.com` returned `0% packet loss`.
- **Windows (by onayon077):** See [transcript-windows.md](transcript-windows.md). (Add Windows summary here).
- **Which shell was easier:** Linux bash was easier to troubleshoot because checking `/etc/netplan/50-cloud-init.yaml` immediately shows the entire interface and DNS configuration in one short, readable YAML file, whereas on Windows settings are split across multiple `netsh` contexts.

## 4. Evidence
- [evidence/01-addr.txt](evidence/01-addr.txt) — proves `enp0s3` was UP with IP `10.0.2.15/24`.
- [evidence/02-route.txt](evidence/02-route.txt) — proves the default route via `10.0.2.2` was present.
- [evidence/03-ping-ip.txt](evidence/03-ping-ip.txt) — proves internet connectivity by IP (`8.8.8.8`) worked (`0% packet loss`).
- [evidence/04-ping-dns.txt](evidence/04-ping-dns.txt) — empty (0 bytes) because the `Temporary failure in name resolution` error was printed to `stderr` instead of `stdout`.
- [evidence/05-resolv.txt](evidence/05-resolv.txt) — proves `/etc/resolv.conf` used the standard `127.0.0.53` stub.
- [evidence/06-hosts.txt](evidence/06-hosts.txt) — proves `/etc/hosts` had no bad overrides.
- [evidence/07-ufw.txt](evidence/07-ufw.txt) — proves `ufw` firewall was inactive.
- [evidence/08-after-ip.txt](evidence/08-after-ip.txt) — proves `ping 8.8.8.8` still worked (`0% packet loss`) after reboot.
- [evidence/09-after-dns.txt](evidence/09-after-dns.txt) — proves `ping google.com` succeeded (`0% packet loss`) after reboot.

## 5. What I would do differently
I checked `/etc/resolv.conf`, `/etc/hosts`, and `ufw` before checking the actual netplan config, which took extra time. Next time, once I see `127.0.0.53` in `/etc/resolv.conf`, I would check `/etc/netplan/*.yaml` immediately. Also, I would redirect `stderr` using `2>&1 | tee` so error messages like `Temporary failure in name resolution` get saved into the evidence `.txt` file instead of producing a 0-byte file.
