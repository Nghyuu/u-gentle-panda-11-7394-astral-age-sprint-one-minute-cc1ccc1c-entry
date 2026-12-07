#!/usr/bin/env bash
# The Starlight Pilgrim — video assembly program.
#
# Builds video.mp4 (vertical 1080x1920, ~60 s, H.264 + AAC) from eight
# original still images in ./stills/ (shot-1.webp ... shot-8.webp) and a
# fully synthesised original soundtrack made with ffmpeg alone.
#
# The eight stills were generated as original artwork for this entry with
# this shared traveller description in every prompt:
#   "hooded traveller woman in a deep violet cloak with gold sigil
#    embroidery, face half in shadow, starlight in her eyes"
# and this shared style: deep-space violet/indigo, teal, gold starlight,
# 1980s New Age space-magic fantasy, soft VHS grain, neon chrome.
#
# Shot prompts (one still each, 7.5 s of screen time per shot):
#   1 OPENING GRAB — traveller on a chrome ridge under a huge ringed
#     planet, her hair streaming as a comet of starlight, looking up.
#   2 She raises a hand; a glowing golden sigil ignites above her palm
#     and teal runes light up in the air around her.
#   3 A comet-whale — a great whale with a comet tail of flowing gold
#     light — swims across a violet nebula sky.
#   4 A chrome geometry temple: mirrored tetrahedra and octahedra
#     orbiting a golden glowing core, traveller small below.
#   5 The traveller rides the comet-whale through a towering stargate
#     ring of brilliant white-gold light.
#   6 Close-up: her face half-lit by starlight, stars in her eyes, a
#     glowing golden sigil burning softly on her open palm.
#   7 A violet nebula blooms into a garden of luminous glass flowers
#     under two moons; the traveller walks among the blooms.
#   8 FINAL (bookend of shot 1) — traveller again on the chrome ridge
#     at dawn, holding the glowing sigil, the comet-whale crossing the
#     rose-gold sky behind her above the ringed planet.
#
# Each still becomes a slow Ken Burns shot (alternating gentle zoom in /
# zoom out), joined by 0.5 s crossfades. The soundtrack is an original
# A-minor synth pad (layered sine tones with slow tremolo), soft filtered
# pink-noise wind, and sparse sine chime pings — all synthesised here.
#
# Usage: ./make_video.sh [stills_dir] [output_mp4]
# Requires: ffmpeg, ffprobe.
set -euo pipefail

STILLS_DIR="${1:-./stills}"
OUT_MP4="${2:-./video.mp4}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

FPS=30
FRAMES=238          # 238 frames @ 30 fps = 7.9333 s per shot
XFADE=0.5           # crossfade seconds between shots
# Total: 8 * 7.9333 - 7 * 0.5 = 59.97 s

echo "== normalising stills to 1080x1920 =="
for i in 1 2 3 4 5 6 7 8; do
  ffmpeg -v error -y -i "$STILLS_DIR/shot-$i.webp" \
    -vf "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920" \
    "$WORK/shot-$i.png"
done

echo "== rendering Ken Burns shots =="
for i in 1 2 3 4 5 6 7 8; do
  if [ $((i % 2)) -eq 1 ]; then
    ZOOM="z='1+0.00042*on'"
  else
    ZOOM="z='1.1-0.00042*on'"
  fi
  ffmpeg -v error -y -loop 1 -framerate $FPS -i "$WORK/shot-$i.png" \
    -vf "scale=2160:3840,zoompan=$ZOOM:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=1080x1920:fps=$FPS,format=yuv420p" \
    -frames:v $FRAMES -c:v libx264 -crf 18 -preset veryfast \
    "$WORK/clip-$i.mp4"
done

echo "== crossfading shots into one picture track =="
# Offsets: shot k starts at k*7.9333 - k*0.5 seconds (k = 1..7).
XFADE_FILTER="[0:v][1:v]xfade=transition=fade:duration=$XFADE:offset=7.4333[x1];"
XFADE_FILTER+="[x1][2:v]xfade=transition=fade:duration=$XFADE:offset=14.8667[x2];"
XFADE_FILTER+="[x2][3:v]xfade=transition=fade:duration=$XFADE:offset=22.3000[x3];"
XFADE_FILTER+="[x3][4:v]xfade=transition=fade:duration=$XFADE:offset=29.7333[x4];"
XFADE_FILTER+="[x4][5:v]xfade=transition=fade:duration=$XFADE:offset=37.1667[x5];"
XFADE_FILTER+="[x5][6:v]xfade=transition=fade:duration=$XFADE:offset=44.6000[x6];"
XFADE_FILTER+="[x6][7:v]xfade=transition=fade:duration=$XFADE:offset=52.0333,format=yuv420p[vout]"
ffmpeg -v error -y \
  -i "$WORK/clip-1.mp4" -i "$WORK/clip-2.mp4" -i "$WORK/clip-3.mp4" \
  -i "$WORK/clip-4.mp4" -i "$WORK/clip-5.mp4" -i "$WORK/clip-6.mp4" \
  -i "$WORK/clip-7.mp4" -i "$WORK/clip-8.mp4" \
  -filter_complex "$XFADE_FILTER" -map "[vout]" \
  -c:v libx264 -crf 23 -preset medium "$WORK/video-only.mp4"

echo "== synthesising original soundtrack (60 s) =="
# A-minor pad: 110 + 220 + 261.63 + 329.63 Hz sines, slow tremolo each.
# Wind: pink noise through a low lowpass, very quiet, slow swell.
# Chimes: short sine pings at 5, 15, 25, 35, 45, 55 s, faded out.
ffmpeg -v error -y -f lavfi -i "sine=frequency=110:sample_rate=48000:duration=60" \
  -f lavfi -i "sine=frequency=220:sample_rate=48000:duration=60" \
  -f lavfi -i "sine=frequency=261.63:sample_rate=48000:duration=60" \
  -f lavfi -i "sine=frequency=329.63:sample_rate=48000:duration=60" \
  -f lavfi -i "anoisesrc=color=pink:sample_rate=48000:duration=60" \
  -f lavfi -i "sine=frequency=880:sample_rate=48000:duration=3" \
  -f lavfi -i "sine=frequency=1046.5:sample_rate=48000:duration=3" \
  -f lavfi -i "sine=frequency=1318.5:sample_rate=48000:duration=3" \
  -f lavfi -i "sine=frequency=784:sample_rate=48000:duration=3" \
  -f lavfi -i "sine=frequency=987.77:sample_rate=48000:duration=3" \
  -f lavfi -i "sine=frequency=1174.66:sample_rate=48000:duration=3" \
  -filter_complex "\
[0:a]volume=0.10,tremolo=f=0.1:d=0.4[p0];\
[1:a]volume=0.09,tremolo=f=0.1:d=0.4[p1];\
[2:a]volume=0.08,tremolo=f=0.11:d=0.4[p2];\
[3:a]volume=0.07,tremolo=f=0.13:d=0.4[p3];\
[4:a]lowpass=f=320,volume=0.05,tremolo=f=0.1:d=0.5[wind];\
[5:a]volume=0.10,afade=t=out:st=0:d=2.5,adelay=5000|5000[c0];\
[6:a]volume=0.10,afade=t=out:st=0:d=2.5,adelay=15000|15000[c1];\
[7:a]volume=0.10,afade=t=out:st=0:d=2.5,adelay=25000|25000[c2];\
[8:a]volume=0.10,afade=t=out:st=0:d=2.5,adelay=35000|35000[c3];\
[9:a]volume=0.10,afade=t=out:st=0:d=2.5,adelay=45000|45000[c4];\
[10:a]volume=0.10,afade=t=out:st=0:d=2.5,adelay=55000|55000[c5];\
[p0][p1][p2][p3][wind][c0][c1][c2][c3][c4][c5]amix=inputs=11:normalize=0,volume=0.9,alimiter=limit=0.9[aout]" \
  -map "[aout]" -c:a aac -b:a 128k "$WORK/audio.m4a"

echo "== muxing picture + sound =="
ffmpeg -v error -y -i "$WORK/video-only.mp4" -i "$WORK/audio.m4a" \
  -map 0:v -map 1:a -c:v copy -c:a copy -shortest \
  -movflags +faststart "$OUT_MP4"

echo "== done: $OUT_MP4 =="
ffprobe -v error -show_entries stream=codec_name,width,height -show_entries format=duration,size \
  -of default=noprint_wrappers=1 "$OUT_MP4"
