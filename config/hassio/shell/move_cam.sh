#!/bin/sh
DST='/media/downloads/!Kamera'
exec 8>/tmp/move_cam.lock
flock -n 8 || exit 0
[ -e "$DST/.mounted" ] || exit 0
find /media -maxdepth 1 -type f -name "*_K[123].mp4" -exec mv -f {} "$DST/" \;
