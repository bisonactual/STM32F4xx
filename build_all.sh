#!/bin/bash
# Build the A7 firmware: every variant in platformio.ini, or the ones named. The .uf2 files land in firmware/, with
# sizes.tsv (variant, RAM, flash). They are built into a temporary folder and take the place of what is in firmware/
# only when every variant asked for is good. PlatformIO must be on the PATH (or in $PIO), and python.
#   ./build_all.sh [env ...]
set -euo pipefail
cd "$(dirname "$0")"
pio=${PIO:-pio}
envs=("$@")
[ ${#envs[@]} -eq 0 ] && mapfile -t envs < <(sed -n 's/^\[env:\(.*\)\]\r*$/\1/p' platformio.ini)
[ ${#envs[@]} -gt 0 ] || { echo "no variants"; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# What an image is: prints "hf" or "sf" (the ELF header's float flag). Fails if the ELF is no ARM one or says neither,
# or if the UF2 does not hold the whole image from 0x08010000 on.
check() {
    python - "$1" "$2" "$3" << 'PY'
import struct, sys
elf, image, uf2 = (open(f, "rb").read() for f in sys.argv[1:4])
if elf[:4] != b"\x7fELF" or struct.unpack_from("<H", elf, 18)[0] != 40:
    sys.exit("not an ARM ELF")
kind = {0x400: "hf", 0x200: "sf"}.get(struct.unpack_from("<I", elf, 36)[0] & 0x600)
if not kind:
    sys.exit("the ELF names no float ABI")
data, at = b"", 0x08010000
for i in range(0, len(uf2), 512):
    m0, m1, flags, addr, n, block, blocks, family = struct.unpack_from("<8I", uf2, i)
    if (m0, m1, addr, block, blocks, family) != (0x0A324655, 0x9E5D5157, at, i // 512, len(uf2) // 512, 0x57755A57):
        sys.exit("bad UF2 block %d" % (i // 512))
    data, at = data + uf2[i + 32:i + 32 + n], at + n
if not image or data[:len(image)] != image:
    sys.exit("the UF2 is not the image just built")
print(kind)
PY
}

failed=()
for e in "${envs[@]}"; do
    rm -f FLEXI_HAL_*_2026*.uf2 ".pio/build/$e"/firmware.{elf,hex,bin}
    echo "== $e"
    if ! "$pio" run -e "$e" > "$tmp/build.log" 2>&1 || ! f=$(ls FLEXI_HAL_*_2026*.uf2 2> /dev/null); then
        tail -20 "$tmp/build.log"
        failed+=("$e")
        continue
    fi
    if ! kind=$(check ".pio/build/$e/firmware.elf" ".pio/build/$e/firmware.bin" "$f"); then
        failed+=("$e")
        continue
    fi
    ram=$(sed -n 's/^RAM:.*used \([0-9]*\) bytes.*/\1/p' "$tmp/build.log")
    flash=$(sed -n 's/^Flash:.*used \([0-9]*\) bytes.*/\1/p' "$tmp/build.log")
    if [ -z "$ram" ] || [ -z "$flash" ]; then echo "no sizes in the build's output"; failed+=("$e"); continue; fi
    echo "RAM $ram, flash $flash, $kind"
    # what the image has, in its name: networking on the W5500, hardware float
    name=${f%.uf2}
    if grep -aq "W5500 sockets network" ".pio/build/$e/firmware.bin"; then name=${name}_W5500NET; fi
    if [ "$kind" = hf ]; then name=${name}_HF; fi
    mv "$f" "$tmp/$name.uf2"
    echo "${f%.uf2}" >> "$tmp/built"
    printf '%s\t%s\t%s\n' "$e" "$ram" "$flash" >> "$tmp/new.tsv"
done
if [ ${#failed[@]} -gt 0 ]; then echo "FAILED: ${failed[*]}. firmware/ is as it was."; exit 1; fi

# Every one is good: the old files of these variants go (whatever their endings said), the new ones come.
mkdir -p firmware
if [ $# -eq 0 ]; then
    rm -f firmware/*.uf2 firmware/sizes.tsv
else
    while read -r b; do rm -f "firmware/$b.uf2" "firmware/${b}"_{W5500NET,HF,W5500NET_HF}.uf2; done < "$tmp/built"
fi
[ -f firmware/sizes.tsv ] && awk -F'\t' 'NR == FNR { new[$1]; next } !($1 in new)' "$tmp/new.tsv" firmware/sizes.tsv >> "$tmp/new.tsv.old"
cat "$tmp"/new.tsv* | sort > "$tmp/sizes.tsv"
mv "$tmp"/*.uf2 "$tmp/sizes.tsv" firmware/
echo "done: ${#envs[@]} in firmware/"
