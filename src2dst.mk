#! /usr/bin/make -f

# should define:
#
#   SRC_PAT = outxx-*.ext1
#   SRC_EXT = .ext1
#   DST_EXT = .ext2
#   SRC2DST = converter $< > $@
#
# SRC_PAT or SRC_EXT may be omitted and will be inferred from the other
#
# SRC2DST may be omitted and inferred from one of FILTER{0,1,2}:
#
#   FILTER0 -> SRC2DST = $(FILTER0) < $< > $@
#   FILTER1 -> SRC2DST = $(FILTER1)   $< > $@
#   FILTER2 -> SRC2DST = $(FILTER2)   $<   $@


# XXX: doesn't work for files with whitespace, globs, or shell metacharacters
#      sorry, what can i say - this is make.


# do annoying checks

ifeq ($(SRC_EXT),)
ifeq ($(SRC_PAT),)
  $(error Must set SRC_EXT=.ext1 or SRC_PAT='*.ext1' )
endif
endif

ifeq ($(DST_EXT),)
  $(error Must set DST_EXT=.ext2 )
endif

ifeq ($(SRC2DST),)
ifneq      ($(FILTER0),)
SRC2DST =   $(FILTER0) < $< > $@
else ifneq ($(FILTER1),)
SRC2DST =   $(FILTER1) $< > $@
else ifneq ($(FILTER2),)
SRC2DST =   $(FILTER2) $< $@
else
define EMSG
Must define SRC2DST='converter $$< > $$@'

OR define one of FILTER{0,1,2}=converter (taking 0,1,2 args, respectively)

    FILTER0=converter -> SRC2DST='converter < $$< > $$@'
    FILTER1=converter -> SRC2DST='converter   $$< > $$@'
    FILTER2=converter -> SRC2DST='converter   $$<   $$@'


endef
  $(error $(EMSG))
endif
endif


# infer SRC_PAT or SRC_EXT from each other if missing

ifeq ($(SRC_EXT),)
SRC_EXT := $(suffix $(SRC_PAT))
else
ifeq ($(SRC_PAT),)
SRC_PAT := *$(SRC_EXT)
endif
endif


# list src & dst files; define default 'all' target and pattern rule/recipe

SRC := $(sort $(wildcard $(SRC_PAT)))
DST := $(SRC:$(SRC_EXT)=$(DST_EXT))

all: $(DST)

%$(DST_EXT): %$(SRC_EXT)
	$(SRC2DST)


# be extra nice and let the user specify a source as if it were a goal

REVERSI := $(filter %$(SRC_EXT),$(MAKECMDGOALS))

ifneq ($(REVERSI),)

MAKEFLAGS += --no-print-directory

$(MAKECMDGOALS): ;

$(MAKECMDGOALS): DWIM

MAIN := $(firstword $(MAKEFILE_LIST))

DWIM:
	@$(MAKE) -f $(MAIN) $(MAKECMDGOALS:$(SRC_EXT)=$(DST_EXT))

.PHONY: DWIM $(MAKECMDGOALS)

endif

