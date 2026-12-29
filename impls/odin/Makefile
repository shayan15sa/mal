ODIN ?= odin

STEP_DIRS = $(wildcard src/step[0-9A]_*/)
BINS = $(patsubst src/%/,%,$(STEP_DIRS))

.PHONY: all clean dist

all: $(BINS)

.SECONDEXPANSION:
step%: src/step% $$(wildcard src/step$$*/*.odin) Makefile
	$(ODIN) build $< -out:$@ $(ODINFLAGS)

dist: mal

mal: stepA_mal
	cp $< $@

clean:
	$(RM) $(BINS) mal
