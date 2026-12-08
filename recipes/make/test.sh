#!/bin/sh
# make/test.sh — runs on the Solaris 7 VM after pkgadd of SSTmake.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
MAKE=${SST_PREFIX}/bin/make

[ -x "$MAKE" ] || { echo "FAIL: $MAKE not executable"; exit 1; }
file "$MAKE" | grep -qi sparc \
    || { echo "FAIL: $MAKE is not SPARC ELF: $(file $MAKE)"; exit 1; }

$MAKE --version | head -1

tmp=/tmp/sst-make-test.$$
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp"

# Build a tiny Makefile that exercises variables, implicit rules,
# substitution, and phony targets — the features every package uses.
cat > "$tmp/Makefile" <<'MK'
NAMES = alpha beta gamma
OUTS  = $(NAMES:%=%.out)

.PHONY: all clean

all: $(OUTS)

%.out:
	@echo "built-$*" > $@

clean:
	@rm -f $(OUTS)
MK

cd "$tmp"
$MAKE > /dev/null 2>&1 || { echo "FAIL: make did not build targets"; exit 1; }
for name in alpha beta gamma; do
    [ -f "$name.out" ] \
        || { echo "FAIL: $name.out not built"; exit 1; }
    content=$(cat "$name.out")
    [ "$content" = "built-$name" ] \
        || { echo "FAIL: $name.out contents wrong ('$content')"; exit 1; }
done

# Phony target cleanup
$MAKE clean > /dev/null 2>&1 || { echo "FAIL: make clean"; exit 1; }
for name in alpha beta gamma; do
    [ ! -f "$name.out" ] \
        || { echo "FAIL: $name.out not removed by clean"; exit 1; }
done

echo "PASS: make smoke test"
