#! /usr/bin/make -f

THISMK = $(lastword $(MAKEFILE_LIST))
CURDIR = $(dir $(THISMK))
DEFS   = $(basename $(THISMK)).defs

# .defs file should define:
#
#   SRC_PAT = outxx-*.ext1
#   SRC_EXT = .ext1
#   DST_EXT = .ext2
#   SRC2DST = converter $< > $@
#
# SRC_EXT is optional and will be inferred from SRC_PAT if omitted

include $(DEFS)
include $(CURDIR)_conv.mk

