#! /usr/bin/make -rf

# should define:
#
#   SRC_INC = outxx-*.ext1
#   SRC_EXT = .ext1
#   DST_EXT = .ext2
#   SRC2DST = converter $< > $@
#
# SRC_INC or SRC_EXT may be omitted and will be inferred from the other
#
# SRC2DST may be omitted and inferred from one of FILTER{0,1,2}:
#
#   FILTER0 -> SRC2DST = $(FILTER0) < $< > $@
#   FILTER1 -> SRC2DST = $(FILTER1)   $< > $@
#   FILTER2 -> SRC2DST = $(FILTER2)   $<   $@


# do annoying checks

define UE
Usage Error:
*** 
endef

ifeq ($(SRC_EXT),)
ifeq ($(SRC_INC),)
  $(error $(UE)Must set SRC_EXT=.ext1 or SRC_INC='*.ext1' )
endif
endif

ifeq ($(DST_EXT),)
  $(error $(UE)Must set DST_EXT=.ext2 )
endif

define EMSG
$(UE)Must define SRC2DST='converter $$< > $$@'

OR define one of FILTER{0,1,2}=converter (taking 0,1,2 args, respectively)

    FILTER0=converter -> SRC2DST='converter < $$< > $$@'
    FILTER1=converter -> SRC2DST='converter   $$< > $$@'
    FILTER2=converter -> SRC2DST='converter   $$<   $$@'


endef

converter_vars := $(filter SRC2DST FILTER0 FILTER1 FILTER2,$(.VARIABLES))
n_conv_vars    := $(words $(converter_vars))

ifeq (0,$(n_conv_vars))
  $(error $(EMSG))
else ifneq (1,$(n_conv_vars))
  $(error $(EMSG)*** Multiple defined: $(converter_vars))
endif

ifeq       ($(SRC2DST),)
ifneq      ($(FILTER0),)
SRC2DST =   $(FILTER0) < $< > $@
else ifneq ($(FILTER1),)
SRC2DST =   $(FILTER1) $< > $@
else ifneq ($(FILTER2),)
SRC2DST =   $(FILTER2) $< $@
else
  $(error $(EMSG))
endif
endif


# infer SRC_INC or SRC_EXT from the other if missing

ifeq ($(SRC_EXT),)
SRC_EXT := $(suffix $(SRC_INC))
else ifeq ($(SRC_INC),)
SRC_INC := *$(SRC_EXT)
endif

ifeq ($(DST_EXT),$(SRC_EXT))
  $(error $(UE)DST_EXT must be different from SRC_EXT )
endif

ifeq ($(SRC_PAT),)
SRC_PAT := %$(SRC_EXT)
endif
ifeq ($(DST_PAT),)
DST_PAT := %$(DST_EXT)
endif

ifeq  ($(filter clean,$(MAKECMDGOALS)),clean)
ifneq (1,$(words $(MAKECMDGOALS)))
  $(error $(UE)Can't mix 'clean' with other targets - sorry)
endif
endif


# SHELL = /bin/bash

# HACK: ensure recipe text is preserved verbatim
# https://savannah.gnu.org/bugs/index.php?67750

 SHELL      = /usr/bin/env
.SHELLFLAGS = /bin/bash -c

.ONESHELL:

.DELETE_ON_ERROR:


# list src & dst files; define default 'all' target and pattern rule/recipe

SRCS := $(shell cashquote -e $(SRC_INC))

# if .ext -> .new.ext,
# want to avoid .new.ext -> .new.new.ext
# or, %.ext -> new.%.ext -> new.new.%.ext

# but note that the other way around is not a problem:
#     .old.ext -> .ext
# unless .old.old.ext files exit  :-x

ifneq ($(filter $(SRC_PAT),$(DST_PAT)),)
SRCS := $(filter-out $(DST_PAT),$(SRCS))
endif

DSTS := $(SRCS:$(SRC_PAT)=$(DST_PAT))

all: $(DSTS)


CLEAN := $(shell cashquote -e $(DSTS))

# use annoying helper vars to tidy up printed clean recipe

nil =
sp  = $(nil) #

define nl =


endef

CLEAN := $(subst $(sp),$(sp)\$(nl)      ,$(CLEAN))

clean:
	$(if $(CLEAN),$(RM) $(CLEAN))


.PHONY: all clean


# XXX: cashquote is used for files with whitespace, globs, and shell
#      metacharacters, but this breaks make's idea of what is up-to-date
#      or not - such targets are phony and must get remade regardless.
#      So, we lamely add bash timestamp comparison to the recipe.
#      (The recipe now lives in the standalone xrun-make-target script.)
#
# XXX: Unfortunately, failed phony targets (eg, with ^C) will not cause make
#      to remove the real unfinished output file.  So we add logic for this.
#
# XXX: Also unfortunately, files with whitespace can't be directly specified
#      as command line goals.  You can either make all targets (the default),
#      or else cashquote the names on the cmdline, eg:
#
#          SRC_EXT=.src DST_EXT=.dst SRC2DST='...' \
#          src2dst.mk $(cashquote "awkward file name"*.src)
#
#      (Works for .dst target names or .src sources via DWIM logic.)
#
#      But, the src2dst shell wrapper script takes care of cashquoting,
#      handling arbitrary filenames with:
#
#          src2dst "awkward file name"*.src

# print command unless -s/--quiet specified
ifeq ($(findstring s,$(firstword X$(MAKEFLAGS))),)
export WANT_ECHO = yes
else
export WANT_ECHO =
endif

shellquote = '$(subst ','\'',$1)'

SQ_SRC2DST = $(call shellquote,$(SRC2DST))


only-cashquoted = $(foreach F,$1,$(if $(findstring $$,$F),$F))
non-cashquoted  = $(foreach F,$1,$(if $(findstring $$,$F),,$F))

CASHQUOTED_SRC := $(call only-cashquoted,$(SRCS))
CASHQUOTED_DST := $(call only-cashquoted,$(DSTS))

.PHONY: $(CASHQUOTED_SRC) $(CASHQUOTED_DST)


export EXPLICITLY_REQUESTED =
$(MAKECMDGOALS): export EXPLICITLY_REQUESTED = yes


# be extra nice and let the user specify a source as if it were a goal

SRC_GOALS := $(filter $(SRCS),$(MAKECMDGOALS))

ifeq ($(SRC_GOALS),)

# normal-looking (ie, non-cashquoted) filenames don't need special treament,
# and make is presumably more efficient at tracking them

$(DST_PAT): $(SRC_PAT)
	$(SRC2DST)


# but, pass cashquoted filenames to helper script

$(CASHQUOTED_SRC): ;

$(CASHQUOTED_DST): $(DST_PAT): $(SRC_PAT)
	@xrun-make-target $< $@ $(SQ_SRC2DST)

else

MAKEFLAGS += --no-print-directory

$(MAKECMDGOALS): ;

$(MAKECMDGOALS): DWIM

MAIN := $(firstword $(MAKEFILE_LIST))

GOALS := $(SRC_GOALS:$(SRC_PAT)=$(DST_PAT))
GOALS += $(filter-out $(SRC_GOALS),$(MAKECMDGOALS))
GOALS := $(sort $(GOALS))

DWIM:
	@$(MAKE) -f $(MAIN) $(GOALS:%="%")

.PHONY: DWIM $(MAKECMDGOALS)

endif

