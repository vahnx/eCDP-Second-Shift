#!/bin/sh
# Converts the opening film and the 24 SOC films of the supplied game to Ogg Theora with the ffmpeg on this PC. Safe to rerun:  sh work/b23/films.sh [quality 0-10]
# work/b23/mods holds the films as they are in the game file (extract.py). ffmpeg reads and decodes them itself; it knows no
# YCgCo to RGB conversion, so the filter does that. The films have no sound of their own.
cd "$(dirname "$0")/../.." || exit 1
mkdir -p outputs/source/films
export Q=${1:-7} V="setparams=colorspace=bt709:range=pc,scale=in_range=pc:out_range=pc,format=yuvj444p,mergeplanes=0x000102:format=gbrp,geq=r='clip(g(X\,Y)-b(X\,Y)+r(X\,Y)\,0\,255)':g='clip(g(X\,Y)+b(X\,Y)-128\,0\,255)':b='clip(g(X\,Y)-b(X\,Y)-r(X\,Y)+256\,0\,255)',setparams=colorspace=gbr:range=pc,scale=out_color_matrix=bt601:out_range=tv,format=yuv420p"
ls work/b23/mods | grep -E "^(adv|soc[0-9]+)\.mods$" | xargs -P 6 -I{} sh -c 'n=$(basename {} .mods); ffmpeg -v error -y -f mods -i work/b23/mods/{} -vf "$V" -r 24 -c:v libtheora -q:v $Q -g 48 -an outputs/source/films/$n.ogv || echo "$n failed"'
du -ch outputs/source/films/*.ogv | tail -1
