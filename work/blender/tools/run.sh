#!/bin/sh
# JS on stdin -> the reference on port $1 (default 8805). Helpers come from work/b3/pre.js.
cat work/b3/pre.js work/blender/tools/lib.js - | curl -s --max-time ${2:-118} --data-binary @- http://127.0.0.1:${1:-8805}/
