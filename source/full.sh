#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-or-later
# [LOGO=1] full.sh [NAMES]: renders apex.sur's wallpapers into out/, on a Mac with ImageMagick. A 16:9 screen gets the middle of the 16:10 one.
set -eu
cd "$(dirname "$0")"; mkdir -p out raw
[ trace -nt main.swift ] || swiftc -O main.swift -o trace
with=(); tag=; more=()
[ -z "${LOGO:-}" ] || { with=(word.metal); more=(-D LOGO=1); tag=-logo; } # apice, sur and estelas have one
for i in cruz:1:2.4 eclipse:2:1.1 apice:3:1.1 sur:4:1.1 rocio:5:1.1 estelas:6:1.1; do
    IFS=: read -r name scene light <<< "$i"
    [ $# = 0 ] || [[ " $* " == *" $name "* ]] || continue
    n=${SAMPLES:-220}; [ $scene = 2 ] || [ $scene = 5 ] && n=$((n * 3 / 2))
    ./trace 1440 3120 $n 0,0,1.6,9,0,0,$light raw/$name$tag-phone.png shapes.metal ${with[@]+"${with[@]}"} org.metal trace.metal -D SCENE=$scene -D FORM=0 ${more[@]+"${more[@]}"}
    ./trace 3840 2400 $n 0,0,1,9,0,0,$light raw/$name$tag-mac.png shapes.metal ${with[@]+"${with[@]}"} org.metal trace.metal -D SCENE=$scene -D FORM=1 ${more[@]+"${more[@]}"}
    for f in phone mac; do magick raw/$name$tag-$f.png -bilateral-blur 9x9+4%+4% -strip raw/$name$tag-$f.miff; done
    magick raw/$name$tag-phone.miff -sampling-factor 4:4:4 -quality 93 out/$name$tag-phone-1440x3120.jpg
    magick raw/$name$tag-mac.miff -sampling-factor 4:4:4 -quality 93 out/$name$tag-mac-16x10-3840x2400.jpg
    magick raw/$name$tag-mac.miff -gravity center -crop 3840x2160+0+0 +repage -sampling-factor 4:4:4 -quality 93 out/$name$tag-monitor-16x9-3840x2160.jpg
    rm raw/$name$tag-*.png raw/$name$tag-*.miff; echo "$name$tag $(date +%T)"
done
