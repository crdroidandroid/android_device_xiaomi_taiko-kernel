# SPDX-License-Identifier: GPL-2.0
# TARGET_KERNEL_SOURCE stub for prebuilt taiko GKI (Image.gz is not built here).
# UAPI from https://android.googlesource.com/kernel/common (android16-6.12),
# version-stamped to stock 6.12.30-android16-5.
# usr/include is made by scripts/regen.sh, the build only copies it.
VERSION = 6
PATCHLEVEL = 12
SUBLEVEL = 30
EXTRAVERSION =
NAME = Taiko GKI headers

PHONY += headers_install all
headers_install:
	@mkdir -p $(O)/usr
	@rsync -a $(shell pwd)/usr $(O)/
	@mkdir -p $(O)/include/generated
	@rsync -a $(shell pwd)/include/generated/ $(O)/include/generated/

all:
	@true

.PHONY: $(PHONY)
