#!/bin/sh
# JS from stdin to the reference on 8818 (pre.js helpers included). Captures go to work/b18/ref.
cat work/b3/pre.js - | curl -s --max-time 118 --data-binary @- http://127.0.0.1:8818/
