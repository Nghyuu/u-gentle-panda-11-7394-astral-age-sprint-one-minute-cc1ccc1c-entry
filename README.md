# The Starlight Pilgrim

[![badge](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)
[![rank](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/Nghyuu/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c-entry/rank.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)
[![reward](https://make.fun/badge/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c/Nghyuu/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c-entry/reward.svg)](https://make.fun/bounty/u-gentle-panda-11-7394-astral-age-sprint-one-minute-cc1ccc1c)

A 60-second vertical pilot for an 80s New Age space-magic fantasy series.
A hooded traveller in a violet cloak walks a chrome ridge beneath a ringed
planet, wakes a glowing sigil, and rides a comet-whale — a great whale with
a tail of gold light — through a stargate of light, past a chrome geometry
temple and a garden of glass flowers under twin moons, returning at dawn to
the ridge where the journey began. Every character, creature, image and
sound is original, made for this entry.

- `video.mp4` — the pilot: vertical 1080x1920, H.264 + AAC, 60 seconds.
- `keyframes.jpg` — the sheet of 8 stills from the video, made with the
  exact commands in the kit's RULES.txt. This is what the judge sees.
- `main.ts` — the entrypoint: copies `keyframes.jpg` to
  `$MAKEFUN_OUTPUT_DIR/entry.png` (or `/output/entry.png`) and prints the
  path. Node 22, standard library only.
- `make_video.sh` — the program that made the video from the eight
  original stills in `stills/` (slow Ken Burns shots, crossfades, and a
  fully synthesised A-minor pad / wind / chime soundtrack, all ffmpeg).
- `stills/` — the eight original still images the video was assembled from.
