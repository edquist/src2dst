
# common stuff for generic conversion

MAKEFLAGS += -j4

ifeq ($(SRC_EXT),)
SRC_EXT := $(suffix $(SRC_PAT))
endif

SRC := $(sort $(wildcard $(SRC_PAT)))
DST := $(SRC:$(SRC_EXT)=$(DST_EXT))

all: $(DST)

%$(DST_EXT): %$(SRC_EXT)
	$(SRC2DST)

include $(CURDIR)_reversi.mk
