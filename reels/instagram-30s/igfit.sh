#!/bin/bash
# Re-frame a 60s Sunday Towers reel (1080x1920) into Instagram's safe area and speed it up 2x.
# Times below are on the ORIGINAL 60s timeline (before the 2x speed-up).
#  - header strip  (y 60-120)   -> scaled .813, placed at y 250
#  - photo/diagram frame (48,293 984x984, centre of the 984x1230 frame) -> 800x800 at y 310
#  - text block    (y 1440-1820) -> scaled .8, placed at y 1130
#  - footer strip  (y 1812-1888) -> scaled .813, placed at y 1446
#  - intro/outro logo area (y 200-1500) is kept as is before 5.3s and from 55.4s
#  - outro scooter rider (y 1540-1830) is lifted to y 500
in="$1"; out="$2"; BG=0xE1D9CE
ffmpeg -v error -y -i "$in" -f lavfi -i "color=c=$BG:s=1080x1920:r=30:d=60" -f lavfi -i anullsrc=r=48000:cl=stereo -filter_complex "
[0:v]fps=30,split=6[a][b][c][d][e][f];
[a]crop=1080:1300:0:200[center];
[b]crop=984:60:48:60,scale=800:49[head];
[c]crop=984:984:48:293,scale=800:800[frame];
[d]crop=984:380:48:1440,scale=787:304[text];
[e]crop=984:76:48:1812,scale=800:62[foot];
[f]crop=1080:290:0:1540[ride];
[1:v][center]overlay=0:200:enable='lt(t,5.3)+gte(t,55.4)'[v1];
[v1][frame]overlay=140:310:enable='between(t,5.3,55.4)'[v2];
[v2][text]overlay=140:1130:enable='between(t,5.3,55.4)'[v3];
[v3][head]overlay=140:250[v4];
[v4][foot]overlay=140:1446[v5];
[v5][ride]overlay=0:500:enable='gte(t,55.4)',setpts=0.5*PTS,fps=30,format=yuv420p[v]" \
 -map "[v]" -map 2:a -t 30 -c:v libx264 -preset slow -crf 16 -profile:v high -c:a aac -b:a 64k -movflags +faststart "$out"
