ODIN ?= odin

SOURCES = $(wildcard step[0-9A]_*.odin)
BINS = $(SOURCES:.odin=)

.PHONY: all clean dist

all: $(BINS)

step%: step%.odin Makefile
	$(ODIN) build $< -file -out:$@ $(ODINFLAGS)

dist: mal

mal: stepA_mal
	cp $< $@

clean:
	$(RM) $(BINS) mal
