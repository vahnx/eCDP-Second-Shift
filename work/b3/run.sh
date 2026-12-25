#!/bin/sh
cat work/b3/pre.js - | curl -s --max-time 118 --data-binary @- http://127.0.0.1:${1:-8791}/
