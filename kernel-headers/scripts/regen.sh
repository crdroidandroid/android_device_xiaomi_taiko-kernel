#!/bin/bash
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: GPL-2.0
#
# Regenerate usr/include from include/uapi and arch/arm64/include/uapi, the way
# "make headers" does. Needs the real unifdef (https://dotat.at/prog/unifdef/) in
# PATH or in $UNIFDEF. Without include guards the headers do not compile, so the
# result is checked for them.
#
# The build does not run this, it only copies usr/include.
#
set -eu -o pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
export UNIFDEF="${UNIFDEF:-unifdef}"
"$UNIFDEF" -V 2>&1 | grep -q '^Version: unifdef' || { echo "unifdef not found" >&2; exit 1; }

new=$(mktemp -d usr/include.XXXXXX)
trap 'rm -rf "$new"' EXIT
chmod 755 "$new"

for src in include/uapi arch/arm64/include/uapi; do
    # arm64 has no asm/a.out.h, so linux/a.out.h is not exported
    (cd $src; find . -name '*.h' ! -path ./linux/a.out.h -printf '%P\n') |
        while read -r h; do
            mkdir -p "$new/$(dirname "$h")"
            echo "$src/$h $new/$h"
        done
done | xargs -P 8 -n 2 scripts/headers_install.sh

# asm-generic wrappers: mandatory-y and generic-y that arm64 does not have itself
sed -nE 's/^(mandatory|generic)-y \+= //p' include/uapi/asm-generic/Kbuild \
        arch/arm64/include/uapi/asm/Kbuild | while read -r h; do
    [ -e "$new/asm/$h" ] || echo "#include <asm-generic/$h>" > "$new/asm/$h"
done

# 32-bit libraries are built with these arm64 headers too (libjni_poweroffalarm),
# and 32-bit compilers have no __uint128_t. Same size and alignment as the real one.
for h in asm/sigcontext.h asm/ptrace.h; do
    grep -q '^#include <linux/types.h>$' "$new/$h"
    sed -i '/^#include <linux\/types.h>$/a \
\
#if !defined(__SIZEOF_INT128__) \&\& !defined(__UINT128_T_COMPAT)\
#define __UINT128_T_COMPAT\
typedef struct { __u64 val[2]; } __attribute__((aligned(16))) __uint128_t;\
#endif' "$new/$h"
done

cp include/generated/uapi/asm/unistd_64.h "$new/asm/"
cp include/generated/uapi/linux/version.h "$new/linux/"

if grep -LE '^[[:space:]]*#[[:space:]]*if' -r "$new" | xargs grep -lE '^#[[:space:]]*define[[:space:]]+_+[A-Za-z0-9_]+_H_*[[:space:]]*$'; then
    echo "include guards are missing in the files above" >&2
    exit 1
fi

rm -rf usr/include
mv "$new" usr/include
trap - EXIT
