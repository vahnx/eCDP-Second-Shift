#!/bin/sh
# Everything at once, about 25 seconds: the shared test suite, 24 shuffled shifts, and pictures of every step.
cd "$(dirname "$0")/../../.." || exit 1
(sh work/b30/sync.sh rush test > work/b30/rush/t.txt 2>&1) & (sh work/b30/rush/sweep.sh > work/b30/rush/s.txt 2>&1) & (sh work/b30/rush/look.sh > work/b30/rush/l.txt 2>&1) & wait
cat work/b30/rush/t.txt work/b30/rush/s.txt work/b30/rush/l.txt | cut -c1-160 | grep -vE "RID|_free|leaked|cleanup"; rm -f work/b30/rush/[tsl].txt
