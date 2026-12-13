#!/usr/bin/env bash
set -euo pipefail

# Usage: ./bandit.sh <level>
# Connect to the OverTheWire Bandit server.

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <level>" >&2
    exit 1
fi

if [[ ! "$1" =~ ^[0-9]+$ ]]; then
    echo "Error: Level must be a number." >&2
    exit 1
fi

if [[ ! "$1" =~ ^([0-9]|1[0-2])$ ]]; then
    echo "Error: Level must be between 0 and 12." >&2
    exit 1
fi

level="$1"
user="bandit${level}"

ssh -p 2220 "${user}@bandit.labs.overthewire.org"
