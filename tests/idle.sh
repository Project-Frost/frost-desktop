#!/bin/bash
# Run from a VT after closing apps. Includes the kernel and background services.
set -eu
samples=${1:-6}
[[ $samples =~ ^[1-9][0-9]*$ ]] || exit 2
peak=0
for ((i=0;i<samples;i++)); do
    used=$(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{if (!a || !t) exit 1; print t-a}' /proc/meminfo)
    if ((used>peak)); then peak=$used; fi
    printf '%s  %d KiB\n' "$(date +%T)" "$used"
    if ((i+1<samples)); then sleep 5; fi
done
printf 'Peak: %d bytes (limit 800000000)\n' "$((peak*1024))"
((peak*1024 <= 800000000))
