#!/usr/bin/env bash

if ! ip route show default | grep -q .; then
    notify-send "Network Status" "Disconnected: no network route"
elif curl -fsS --max-time 4 -o /dev/null \
    https://connectivitycheck.gstatic.com/generate_204; then
    notify-send "Network Status" "Internet is working ✓"
else
    notify-send "Network Status" "Connected to network, but internet may not be working ✗"
fi
