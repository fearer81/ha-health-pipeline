#!/bin/sh
TMP=/media/rec_tmp
PIDF=/tmp/rec_k1.pid
LOG=/tmp/rec_k1.log
mkdir -p "$TMP"
dziala() { [ -s "$PIDF" ] && grep -q rec_tmp "/proc/$(cat $PIDF)/cmdline" 2>/dev/null; }

dziala && { echo ok; exit 0; }

ffmpeg -nostdin -loglevel warning \
  -rtsp_transport tcp -i rtsp://127.0.0.1:8554/kamera \
  -map 0:v:0 -map 0:a:0 -c:v copy \
  -c:a aac -b:a 128k -af aresample=async=1 \
  -t 14400 "$TMP/$(date +%Y%m%d-%H%M%S)_K1.mkv" \
  >"$LOG" 2>&1 </dev/null &
echo $! > "$PIDF"

sleep 10
if dziala; then echo ok; else tail -n 3 "$LOG"; fi
