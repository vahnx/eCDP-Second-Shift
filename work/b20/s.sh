#!/bin/sh
# JS from stdin to the reference on 8820. Captures go to work/b20/ref.
curl -s --max-time 118 --data-binary @- http://127.0.0.1:8820/
