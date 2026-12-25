/* SPDX-License-Identifier: GPL-2.0 WITH Linux-syscall-note */
#define __ASM_GENERIC_BITS_PER_LONG

/*
 * In order to keep safe and avoid regression, only unify uapi
 * bitsperlong.h for some archs which are using newer toolchains
 * that have the definitions of __CHAR_BIT__ and __SIZEOF_LONG__.
 * See the following link for more info:
 * https://lore.kernel.org/linux-arch/b9624545-2c80-49a1-ac3c-39264a591f7b@app.fastmail.com/
 */
#define __BITS_PER_LONG (__CHAR_BIT__ * __SIZEOF_LONG__)

#define __BITS_PER_LONG_LONG 64

