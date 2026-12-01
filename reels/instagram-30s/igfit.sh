#!/bin/bash
# Re-frame a 60s Sunday Towers reel (1080x1920) for Instagram and speed it up 2x.
# Tall phones zoom 9:16 reels to fill the screen and cut ~50px off each side; the like/comment buttons
# cover x > ~920 from y ~1290 down, the caption covers y > ~1650. Everything that matters is kept in a
# centred column x 180-900, y 250-1400. Times below are on the ORIGINAL 60s timeline.
#  - header strip  (y 60-120)            -> 720 wide at y 250
#  - photo/diagram frame (48,293 984x984) -> 720x720 at y 305
#  - text block    (y 1440-1820)          -> 720 wide at y 1045
#  - footer strip  (y 1812-1888)          -> 720 wide at y 1340, only 5.2-55.4s (it would cover the intro/outro e/ts logo)
#  - intro/outro logo area (y 200-1500) kept as is before 5.3s and from 55.4s; outro rider lifted to y 500
in="$1"; out="$2"; BG=0xE1D9CE
ffmpeg -v error -y -i "$in" -f lavfi -i "color=c=$BG:s=1080x1920:r=30:d=60" -f lavfi -i anullsrc=r=48000:cl=stereo -filter_complex "
[0:v]fps=30,split=6[a][b][c][d][e][f];
[a]crop=1080:1300:0:200[center];
[b]crop=984:60:48:60,scale=720:44[head];
[c]crop=984:984:48:293,scale=720:720[frame];
[d]crop=984:380:48:1440,scale=720:278[text];
[e]crop=984:76:48:1812,scale=720:56[foot];
[f]crop=1080:290:0:1540[ride];
[1:v][center]overlay=0:200:enable='lt(t,5.3)+gte(t,55.4)'[v1];
[v1][frame]overlay=180:305:enable='between(t,5.3,55.4)'[v2];
[v2][text]overlay=180:1045:enable='between(t,5.3,55.4)'[v3];
[v3][head]overlay=180:250[v4];
[v4][foot]overlay=180:1340:enable='between(t,5.2,55.4)'[v5];
[v5][ride]overlay=0:500:enable='gte(t,55.4)',setpts=0.5*PTS,fps=30,format=yuv420p,setsar=1[v]" \
 -map "[v]" -map 2:a -t 30 -c:v libx264 -preset slow -crf 16 -profile:v high -c:a aac -b:a 64k -movflags +faststart "$out"
