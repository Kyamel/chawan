#!/bin/sh
# Same checks as run.sh, but several tests at a time (JOBS, default: nproc).
if test -z "$CHA"
then	test -f ../../cha && CHA=../../cha || CHA=cha
fi
export CHA
printf '%s\n' *.html | xargs -P "${JOBS:-$(nproc)}" -I{} sh -c '
	h=$1
	expected=${h%.html}.expected
	if ! test -f "$expected"
	then	printf "WARNING: expected file not found for %s\n" "$h"
		exit 0
	fi
	if ! out=$("$CHA" -C config.toml "$h" </dev/null | diff "$expected" -)
	then	printf "FAIL: %s\n%s\n" "$h" "$out"
		exit 1
	fi
' sh {}
