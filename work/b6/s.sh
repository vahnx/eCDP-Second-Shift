#!/bin/sh
# s.sh prefix files...: sheet of matching captures in time order
P=$1; shift; python work/b3/sheet.py work/b3/$P.png 0.5 $(ls -tr work/b3/$1*.png)
