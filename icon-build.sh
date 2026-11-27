#!/bin/sh
# Builds icon-512.png / icon-192.png from icon-road.svg (the picture) plus "RRS" painted on the road.
# The lettering is drawn flat, then perspective-distorted onto the road so it shares the road's vanishing point.
# Needs ImageMagick 7 (magick) with librsvg and the Arial Black font.
set -e
S=4                      # work at 4x (2048px) then scale down for clean edges
VX=256; VY=111.6         # vanishing point (matches icon-road.svg)
RT=34; H=200             # road half-width at the horizon line y=200
YB=462; YT=345           # where the bottom / top of the lettering sit on screen
F=0.74                   # lettering width as a fraction of the road width
hw(){ awk -v y="$1" -v rt=$RT -v h=$H -v vy=$VY -v f=$F 'BEGIN{print f*rt*(y-vy)/(h-vy)}'; }
BW=$(hw $YB); TW=$(hw $YT)
magick -density 384 -background none RSVG:icon-road.svg -resize 2048x2048 /tmp/rrs-bg.png
magick -background none -fill white -font Arial-Black -pointsize 400 label:RRS -trim +repage /tmp/rrs-txt.png
W=$(magick identify -format %w /tmp/rrs-txt.png); HT=$(magick identify -format %h /tmp/rrs-txt.png)
P=$(awk -v s=$S -v vx=$VX -v bw=$BW -v tw=$TW -v yb=$YB -v yt=$YT -v w=$W -v h=$HT 'BEGIN{
  printf "0,0 %f,%f  %d,0 %f,%f  0,%d %f,%f  %d,%d %f,%f", (vx-tw)*s,yt*s, w,(vx+tw)*s,yt*s, h,(vx-bw)*s,yb*s, w,h,(vx+bw)*s,yb*s }')
magick /tmp/rrs-txt.png -background none -mattecolor none -virtual-pixel transparent -define distort:viewport=2048x2048+0+0 -distort Perspective "$P" /tmp/rrs-txtp.png
magick /tmp/rrs-bg.png /tmp/rrs-txtp.png -composite /tmp/rrs-big.png
magick /tmp/rrs-big.png -filter Lanczos -resize 512x512 -depth 8 icon-512.png
magick /tmp/rrs-big.png -filter Lanczos -resize 192x192 -depth 8 icon-192.png
echo "built icon-512.png icon-192.png"
