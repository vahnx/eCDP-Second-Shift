#!/bin/sh
# Films the original: films.sh freezer vat ... (parts of films.js). Start boot.sh first. Each part 10 to 40 s.
cd "$(dirname "$0")/../.."
for n in ${*:-freezer vat move tip bag bag2 bag3}; do echo "$n $(awk -v n="$n" '/^\/\/-- /{on=($2==n);next} on' work/hash3d/films.js | sh work/hash3d/run.sh 60)"; done
