/* SPDX-License-Identifier: GPL-2.0 WITH Linux-syscall-note */
#define _XT_HELPER_H

struct xt_helper_info {
	int invert;
	char name[30];
};
