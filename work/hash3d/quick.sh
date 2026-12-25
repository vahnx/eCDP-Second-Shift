#!/bin/sh
# Only the changed scripts of add/ into the copy, then the tests.
cd "$(dirname "$0")"; cp add/*.gd look3d.* copies/game/ 2>/dev/null; sh test.sh 60
