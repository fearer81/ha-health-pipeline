#!/bin/sh
TMP=/media/rec_tmp
PIDF=/tmp/rec_k1.pid
exec 9>/tmp/rec_k1_stop.lock
flock -n 9 || exit 0

if [ -s "$PIDF" ]; then
  P=$(cat "$PIDF")
  if grep -q rec_tmp "/proc/$P/cmdline" 2>/dev/null; then
    kill "$P"
    i=0
    while grep -q rec_tmp "/proc/$P/cmdline" 2>/dev/null && [ $i -lt 30 ]; do
      sleep 1; i=$((i + 1))
    done
  fi
  rm -f "$PIDF"
fi

for F in "$TMP"/*.mkv; do
  [ -s "$F" ] || continue
  OUT="${F%.mkv}.mp4"
  ffmpeg -nostdin -y -loglevel error -i "$F" -map 0 -c copy "$OUT" \
    && mv -f "$OUT" /media/ && rm -f "$F"
done

sh /config/shell/move_cam.sh
