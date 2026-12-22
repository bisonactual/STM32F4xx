#!/bin/bash
# Build the A7 firmware: every variant in platformio.ini, or the ones named. The .uf2 files land in firmware/, with
# sizes.tsv (variant, RAM, flash). PlatformIO must be on the PATH (or in $PIO), and python.
#   ./build_all.sh [env ...]
set -euo pipefail
cd "$(dirname "$0")"
pio=${PIO:-pio}
envs=("$@")
[ ${#envs[@]} -eq 0 ] && mapfile -t envs < <(sed -n 's/^\[env:\(.*\)\]\r*$/\1/p' platformio.ini)
mkdir -p firmware
touch firmware/sizes.tsv
failed=()
for e in "${envs[@]}"; do
    rm -f FLEXI_HAL_*_2026*.uf2
    echo "== $e"
    if ! "$pio" run -e "$e" > firmware/build.log 2>&1 || ! ls FLEXI_HAL_*_2026*.uf2 > /dev/null 2>&1; then
        tail -20 firmware/build.log
        failed+=("$e")
        continue
    fi
    grep -E '^(RAM|Flash):' firmware/build.log
    f=$(ls FLEXI_HAL_*_2026*.uf2)
    name=${f%.uf2}
    # the variants with Ethernet carry the change: their names say so
    if grep -aq "W5500 sockets network" ".pio/build/$e/firmware.bin"; then name=${name}_W5500NET; fi
    mv "$f" "firmware/$name.uf2"
    ram=$(sed -n 's/^RAM:.*used \([0-9]*\) bytes.*/\1/p' firmware/build.log)
    flash=$(sed -n 's/^Flash:.*used \([0-9]*\) bytes.*/\1/p' firmware/build.log)
    grep -v "^$e	" firmware/sizes.tsv > firmware/sizes.new || true
    printf '%s\t%s\t%s\n' "$e" "$ram" "$flash" >> firmware/sizes.new
    sort -o firmware/sizes.tsv firmware/sizes.new && rm firmware/sizes.new
done
rm -f firmware/build.log
if [ ${#failed[@]} -gt 0 ]; then echo "FAILED: ${failed[*]}"; exit 1; fi
echo "done: firmware/"
