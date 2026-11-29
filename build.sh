#!/usr/bin/env bash
# Build the "Nine seconds before the deadline" video (9:16, 1080x1920).
# All rendering is ffmpeg: a title, a 9-to-1 countdown (one clip per digit), a zero
# card, five punch cards, then make.fun's referral end card played after the body.
set -euo pipefail
cd "$(dirname "$0")"
FONT="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT2="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
W=1080; H=1920
FPS=30

for f in "$FONT" "$FONT2"; do
  [ -f "$f" ] || { echo "missing font: $f" >&2; exit 1; }
done

# ---- 1. The 9-to-0 countdown segment (the core of the video) ----
# Each number gets its own 1.6s clip: a huge number, colour shifting to red as it runs out.
rm -f seg_*.mp4
for n in 9 8 7 6 5 4 3 2 1; do
  # colour ramps from bright cyan (early) to hot red (late)
  case $n in
    9|8|7) COL="0x66ccff" ;;
    6|5|4) COL="0xffcc33" ;;
    *)     COL="0xff3b30" ;;
  esac
  ffmpeg -y -v error -f lavfi -i "color=c=0x0a0a12:s=${W}x${H}:d=1.6:r=${FPS}" \
    -vf "drawtext=fontfile=${FONT}:text='${n}':fontcolor=${COL}:fontsize=760:x=(w-text_w)/2:y=(h-text_h)/2-140, \
         drawtext=fontfile=${FONT2}:text='SECONDS LEFT':fontcolor=0xffffff@0.85:fontsize=64:x=(w-text_w)/2:y=(h/2)+320" \
    seg_${n}.mp4 2>/dev/null
done

# ---- 2. "ZERO" — the clock hits zero ----
ffmpeg -y -v error -f lavfi -i "color=c=0x140000:s=${W}x${H}:d=1.4:r=${FPS}" \
  -vf "drawtext=fontfile=${FONT}:text='0':fontcolor=0xff3b30:fontsize=820:x=(w-text_w)/2:y=(h-text_h)/2-140, \
       drawtext=fontfile=${FONT2}:text='THE DEADLINE':fontcolor=0xffffff@0.9:fontsize=68:x=(w-text_w)/2:y=(h/2)+330" \
  seg_zero.mp4 2>/dev/null

# ---- 3. punchline cards (each 2.0s) ----
mkcard() {
  local out="$1"; shift
  local lines=("$@")
  local vf=""
  local y=700
  for ln in "${lines[@]}"; do
    # scale font by length
    local fs=96
    if [ ${#ln} -gt 22 ]; then fs=72; fi
    if [ ${#ln} -gt 34 ]; then fs=54; fi
    vf+="drawtext=fontfile=${FONT}:text='${ln}':fontcolor=0xffffff:fontsize=${fs}:x=(w-text_w)/2:y=${y},"
    y=$((y+130))
  done
  vf="${vf%,}"
  ffmpeg -y -v error -f lavfi -i "color=c=0x0a0a12:s=${W}x${H}:d=2.0:r=${FPS}" -vf "$vf" "$out" 2>/dev/null
}

mkcard card1.mp4 "Entries keep" "landing."
mkcard card2.mp4 "The board keeps" "shifting."
mkcard card3.mp4 "Nobody blinks." ""
mkcard card4.mp4 "Every second" "is a place."
mkcard card5.mp4 "Then it locks."

# ---- 4. Title / hook (2.2s) ----
ffmpeg -y -v error -f lavfi -i "color=c=0x0a0a12:s=${W}x${H}:d=2.2:r=${FPS}" \
  -vf "drawtext=fontfile=${FONT}:text='9 SECONDS':fontcolor=0x66ccff:fontsize=150:x=(w-text_w)/2:y=760, \
       drawtext=fontfile=${FONT}:text='BEFORE THE':fontcolor=0xffffff:fontsize=92:x=(w-text_w)/2:y=940, \
       drawtext=fontfile=${FONT}:text='DEADLINE':fontcolor=0xff3b30:fontsize=150:x=(w-text_w)/2:y=1060" \
  hook.mp4 2>/dev/null

# ---- 5. concat the story ----
printf "file 'hook.mp4'\n" > list.txt
for n in 9 8 7 6 5 4 3 2 1; do echo "file 'seg_${n}.mp4'" >> list.txt; done
echo "file 'seg_zero.mp4'" >> list.txt
for c in card1 card2 card3 card4 card5; do echo "file '${c}.mp4'" >> list.txt; done
ffmpeg -y -v error -f concat -safe 0 -i list.txt -c copy body_raw.mp4 2>/dev/null

# ---- 6. silent audio track (AAC) for X compatibility on the body ----
ffmpeg -y -v error -i body_raw.mp4 -f lavfi -i anullsrc=channel_layout=stereo:sample_rate=44100 \
  -c:v copy -c:a aac -shortest -b:a 128k body.mp4 2>/dev/null

echo "body duration:"
ffprobe -v error -show_entries format=duration -of csv=p=0 body.mp4
ls -la body.mp4

# ---- 7. end card after the body, and the final render ----
ffmpeg -y -v error -i assets/endcard-9x16.webm -vf "scale=${W}:${H},fps=${FPS}" \
  -c:v libx264 -pix_fmt yuv420p -an endcard_clip.mp4 2>/dev/null
printf "file 'body.mp4'\nfile 'endcard_clip.mp4'\n" > final_list.txt
ffmpeg -y -v error -f concat -safe 0 -i final_list.txt \
  -c:v libx264 -pix_fmt yuv420p -c:a aac -b:a 128k nine-seconds-before-the-deadline.mp4 2>/dev/null

# ---- 8. report what we made, so a wrong frame size or codec is caught here ----
echo "final: nine-seconds-before-the-deadline.mp4"
ffprobe -v error -select_streams v:0 \
  -show_entries stream=codec_name,width,height -of default=nw=1 nine-seconds-before-the-deadline.mp4
ffprobe -v error -show_entries format=duration -of csv=p=0 nine-seconds-before-the-deadline.mp4
ls -la nine-seconds-before-the-deadline.mp4