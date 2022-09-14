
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

