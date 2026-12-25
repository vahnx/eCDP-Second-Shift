#!/bin/sh
# JS on stdin -> the reference on port 8811. Start it first: NODE_PATH=... node work/hash3d/ref.cjs 8811
CAP="process.env.CAPDIR='work/hash3d/cap/';"
(echo "$CAP"; cat work/b3/pre.js work/blender/tools/lib.js -) | curl -s --max-time ${1:-118} --data-binary @- http://127.0.0.1:8811/
