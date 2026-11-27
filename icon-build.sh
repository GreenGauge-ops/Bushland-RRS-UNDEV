#!/bin/sh
# Builds icon-512.png / icon-192.png from icon-map.svg. Needs ImageMagick 7 (magick).
set -e
magick -density 384 -background none icon-map.svg -resize 2048x2048 /tmp/rrsu-big.png
magick /tmp/rrsu-big.png -filter Lanczos -resize 512x512 -depth 8 icon-512.png
magick /tmp/rrsu-big.png -filter Lanczos -resize 192x192 -depth 8 icon-192.png
echo "built icon-512.png icon-192.png"
