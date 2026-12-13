# Lab 8 — Bandit 0–12, and my first Bash script

**Student:** Nuraly Kuspek
**Course:** Operating System Architecture
**Date:** 13 December 2026
**Work format:** Individual

## Objective

The goal of this lab was to practice Linux commands, SSH,
file searching, text processing, decoding, decompression,
and Bash scripting.

I used a Bash terminal on Windows to connect to the
OverTheWire Bandit server.

## Levels

| Level | Command | Reasoning |
|---|---|---|
| 0 → 1 | `ls; cat readme` | The password was stored in the readme file in the home directory. |
| 1 → 2 | `cat ./-` | I used a relative path because a single dash normally means standard input. |
| 2 → 3 | `cat "./--spaces in this filename--"` | The filename contained spaces and started with dashes, so I used quotes and a relative path. |
| 3 → 4 | `cd inhere; ls -la; cat ...Hiding-From-You` | The password was stored in a hidden file, which I found using ls -la. |
| 4 → 5 | `cd inhere; file ./*; cat ./-file07` | The file command showed that -file07 was the only ASCII text file. |
| 5 → 6 | `cd inhere; find . -type f -size 1033c ! -executable; cat ./maybehere07/.file2` | I searched for a non-executable file with an exact size of 1033 bytes. |
| 6 → 7 | `find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null; cat /var/lib/dpkg/info/bandit7.password` | I searched using the required owner, group and file size while hiding permission errors. |
| 7 → 8 | `grep millionth data.txt` | The password was located next to the word millionth. |
| 8 → 9 | `sort data.txt \| uniq -u` | Sorting grouped identical lines together, allowing uniq to find the line that appeared only once. |
| 9 → 10 | `strings data.txt \| grep '==='` | I extracted readable strings and searched for lines containing equal signs. |
| 10 → 11 | `base64 -d data.txt` | The file contained Base64-encoded data, so I decoded it. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | I reversed the ROT13 encoding by shifting letters by 13 positions. |
| 12 → 13 | `xxd -r`, `file`, `gzip`, `bzip2`, `tar` | The file was a hexadecimal dump containing multiple layers of compressed data. |

## Level 12 — Detailed commands

First, I created a temporary working directory and
converted the hexadecimal dump into binary data.

```bash
cd "$(mktemp -d)"
cp ~/data.txt .
xxd -r data.txt data
file data
```

I removed the first GZIP layer:

```bash
mv data data.gz
gzip -d data.gz
file data
```

Then I decompressed the BZIP2 file:

```bash
mv data data.bz2
bzip2 -d data.bz2
file data
```

I removed another GZIP layer:

```bash
mv data data.gz
gzip -d data.gz
file data
```

I extracted two TAR archives:

```bash
tar -xf data
ls -la
file data5.bin

tar -xf data5.bin
ls -la
file data6.bin
```

I decompressed the next BZIP2 file:

```bash
mv data6.bin data6.bz2
bzip2 -d data6.bz2
file data6
```

Finally, I extracted the remaining TAR archive and
decompressed the last GZIP file:

```bash
tar -xf data6
ls -la
file data8.bin

mv data8.bin data8.gz
gzip -d data8.gz
file data8
cat data8
```

This revealed the password for Bandit 13.

## The script

The script [bandit.sh](scripts/bandit.sh) automates
SSH connections to the Bandit server.

Usage:

```bash
./scripts/bandit.sh 5
```

The script checks:

1. Exactly one argument must be provided.
2. The argument must contain only digits.
3. The level must be between 0 and 12.

Invalid arguments produce an error message on standard
error and return exit code 1.

The script uses `set -euo pipefail` and quoted variables.
It replaces the repetitive SSH connection command by
automatically building the correct username.

Passwords are not stored in the script.

## What did not work the first time

At the beginning, my SSH connection failed with
Permission denied. I was still in my local terminal,
so cat readme returned No such file or directory.

I learned to check the terminal prompt before running
commands intended for the remote server.

During Level 12, copying a command also introduced
unwanted terminal characters and caused a command
not found error. I fixed it by entering the command again.

The script utility was not available in my Windows
terminal, so I used tee to record the SSH session.

## Evidence

- [Successful connection to Bandit 5](evidence/script-run-level-5.txt)
- [Script refusal without arguments](evidence/script-run-no-argument.txt)
- [ShellCheck results](evidence/shellcheck-clean.txt)

## Security

All Bandit passwords were kept outside the repository.
No passwords are included in this README, the Bash
script, or the evidence files.

## Conclusion

In this lab, I completed Bandit levels 0–12 and learned
how to search for files, process text, decode data,
extract archives, and automate SSH connections.

I also learned how to validate Bash script arguments
and use ShellCheck to check script quality.
