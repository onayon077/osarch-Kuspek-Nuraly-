# Lab 7 — CLI dojo

**Student:** Nuraly Kuspek  
**Partner:** [add partner name if applicable]  
**Date:** 6 December 2026  
**Started:** 18:06 · **Twenty challenges completed:** 18:38  
**Environment:** Windows 11 guest in Oracle VirtualBox; Command Prompt (CMD), not PowerShell.  
**Working folder in guest:** `C:\dojo`

## Twenty challenges

These are the commands I executed in the Windows guest. The times are from `time /t` after each challenge.

| # | Challenge | Command(s) that worked | Time |
|---|---|---|---|
| 1 | Print current folder | `cd` | 18:07 |
| 2 | Create nested folders | `mkdir C:\dojo\a\b\c` | 18:10 |
| 3 | Write date to info.txt | `date /t > C:\dojo\info.txt` | 18:11 |
| 4 | Append computer name and show file | `echo %COMPUTERNAME% >> C:\dojo\info.txt ; type C:\dojo\info.txt` | 18:12 |
| 5 | Show environment variables | `echo %USERPROFILE% ; echo %COMPUTERNAME%` | 18:13 |
| 6 | List net*.exe in System32 | `dir /b C:\Windows\System32\net*.exe` | 18:13 |
| 7 | Count DLL files in System32 | `dir /b /a-d C:\Windows\System32\*.dll \| find /c /v ""` | 18:14 |
| 8 | Show IPv4 and default gateway | `ipconfig \| findstr /C:"IPv4" /C:"Default Gateway"` | 18:15 |
| 9 | Find MAC address | `getmac` | 18:16 |
| 10 | Ping gateway twice | `ping -n 2 10.0.2.1` | 18:16 |
| 11 | Find ubuntu.com address and DNS server | `nslookup ubuntu.com` | 18:17 |
| 12 | Trace route without DNS lookups | `tracert -d 8.8.8.8` | 18:17 |
| 13 | Find PID listening on port 135 | `netstat -ano \| findstr :135` | 18:18 |
| 14 | Find program name for that PID | `tasklist /FI "PID eq 672"` | 18:19 |
| 15 | Start then terminate Notepad | `start notepad.exe ; taskkill /IM notepad.exe /F` | 18:20 |
| 16 | List svchost processes and their services | `tasklist /svc /FI "IMAGENAME eq svchost.exe"` | 18:21 |
| 17 | List paths modified in last 7 days | `forfiles /P C:\Windows\Logs /S /D -7 /C "cmd /c echo @path"` | 18:22 |
| 18 | Show last boot time | `systeminfo \| findstr /C:"System Boot Time"` | 18:23 |
| 19 | Mirror dojo, exclude TXT, write log | `robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt /LOG:C:\dojo\evidence\robocopy.log` | 18:24 |
| 20 | Check system files without repair (Admin) | `sfc /verifyonly > C:\dojo\evidence\sfc-verify.txt 2>&1` | 18:38 |

## Results

- Challenge 7: **3,441** `.dll` files counted in `C:\Windows\System32`.
- Challenge 8: IPv4 **10.0.2.15** and default gateway **10.0.2.1**.
- Challenge 9: MAC address **08-00-27-E9-B0-17**.
- Challenge 10: two packets received, zero lost.
- Challenge 11: DNS server **dns.google (8.8.8.8)**; `ubuntu.com` resolved to **185.125.190.20**, **185.125.190.29** and **185.125.190.21** (also IPv6 addresses).
- Challenge 12: `tracert -d` reached **8.8.8.8**.
- Challenges 13–14: PID **672** was listening on TCP port 135; `tasklist` identified **svchost.exe**. When I reran Challenge 13 for the evidence, the PID was **448** because the VM had restarted.
- Challenge 18: the first observed boot time was **6 December 2026, 18:05:25**; the later evidence run showed **18:33:45** after a restart.
- Challenge 19: `robocopy` copied the directory structure, excluded `.txt` files, and reported **0 failed**. The evidence rerun used `/TEE` to append the log output to the main evidence file.
- Challenge 20: `sfc /verifyonly` reported **"Windows Resource Protection did not find any integrity violations."** No files were repaired.

## Read the help

- **Challenge 17:** `forfiles /?` — `/P` chooses the base folder, `/S` searches subfolders, `/D -7` selects entries by modification date within the last seven days, and `/C` runs the output command. My original command also printed some directory paths; this is visible in the evidence.
- **Challenge 19:** `robocopy /?` — `/MIR` mirrors the directory tree, `/XF *.txt` excludes text files, and `/LOG:<file>` writes a log. For the evidence rerun I added `/TEE` and redirected output with `>>`. **Caution:** `/MIR` may delete extra destination files.

## Five hardest challenges

The text file [`evidence/output-for-five-hardest.txt`](evidence/output-for-five-hardest.txt) contains the captured outputs for **13, 17, 18, 19 and 20**, with section headers. Outputs were collected through CMD redirection. The Challenge 20 lines in the complete evidence copy were recovered from the separately redirected `sfc-verify.txt`, whose output was verified in CMD. This is text evidence, not screenshots.

## What did not work the first time

- I initially needed to distinguish example prompt text from actual CMD commands.
- The first `robocopy` command tried to write the log directly into `C:\` and failed with **Access is denied**. Saving the log under `C:\dojo\evidence` solved it.
- My first `sfc /verifyonly` attempt ran in a normal CMD window and reported that administrator rights were required. I reopened **Administrator: Command Prompt** and reran the command successfully.
- When combining the SFC output into the five-hardest evidence file, the text did not appear as expected. I kept the separately redirected `sfc-verify.txt` output and restored that verified text to the final evidence copy.

## AI use

I used **ChatGPT** for command guidance, explaining options, resolving errors, and helping organize this README. I ran the commands in my Windows 11 virtual machine and checked their outputs myself.

## Submission

GitHub folder: `labs/lab07-cli-dojo/`
