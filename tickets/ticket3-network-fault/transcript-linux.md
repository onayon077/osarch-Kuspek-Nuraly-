# Linux Diagnostic Transcript — Ticket 3

- **VM:** Ubuntu (VirtualBox)
- **Investigator:** Akhmetov

| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `ping -c 4 8.8.8.8` (baseline) | 4 replies, 0% packet loss | 4 replies, 0% packet loss ([`evidence/linux-before-fault.txt`](evidence/linux-before-fault.txt)) | Baseline network connectivity confirmed before fault injection. |
| `ping -c 4 google.com` (baseline) | 4 replies, 0% packet loss | 4 replies, 0% packet loss ([`evidence/linux-before-fault.txt`](evidence/linux-before-fault.txt)) | Baseline DNS resolution confirmed before fault injection. |
