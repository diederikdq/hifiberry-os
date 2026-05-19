#!/bin/bash

# HiFiBerry Snapcast MPRIS start script.
# Runs snapcastmpris bridge and ensures required dependencies are available.

set -e

CURRENT_USER=$(whoami)
if [ "$CURRENT_USER" != "root" ]; then
  echo "Error: snapcastmpris should be started as root" >&2
  exit 1
fi

# check required binaries
for bin in snapclient python3; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "Error: required binary '$bin' is not installed" >&2
    exit 1
  fi
done

# check sound card
if ! /usr/bin/config-soundcard --detect >/dev/null 2>&1; then
  echo "No sound card detected; not starting snapcastmpris" >&2
  exit 1
fi

# As a safe default, run with ALSA volume sync disabled. Optional config may override.
# If the snapcastmpris binary supports --sync-alsa-volume, use it from config.

EXTRA_ARGS=""
if [ -f "/etc/snapcastmpris.conf" ]; then
  # detect the flag in a simple way (user can set sync-alsa-volume=true)
  if grep -q "sync_alsa_volume[[:space:]]*=\(true\|yes\)" /etc/snapcastmpris.conf; then
    EXTRA_ARGS="--sync-alsa-volume"
  fi
fi

exec /usr/bin/python3 /usr/bin/snapcastmpris.py $EXTRA_ARGS
