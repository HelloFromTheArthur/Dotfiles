#!/bin/bash

# --- Sleep Reminder Script (GUI + Double Warning + Midnight Shutdown) ---
QUESTION="Is that stuff really that important?"
TIMEOUT=60  # seconds before auto-shutdown

HOUR=$(date +%H)
MIN=$(date +%M)

# ----------------------------
# 💀 00:00 → NO popup, shutdown
# ----------------------------
if [[ "$HOUR" == "1" ]]; then
  notify-send "💤 It's midnight!" "No excuses — shutting down..."
  systemctl poweroff
  exit 0
fi

# Function for GUI popup logic
ask_user() {
  zenity --question \
    --title="💤 Sleep Reminder" \
    --text="$QUESTION" \
    --timeout=$TIMEOUT \
    --ok-label="Yes" \
    --cancel-label="No" \
    2>/dev/null

  # $? == 0 means Yes
  if [[ $? -eq 0 ]]; then
    notify-send "😐 Okay then..." "Don't stay up too late."
    exit 0
  else
    notify-send "💤 Shutting down..." "Good night 😴"
    systemctl poweroff
  fi
}

# ----------------------------
# 23:00 → First popup
# ----------------------------
if [[ "$HOUR" == "22" && "$MIN" -ge 0 && "$MIN" -lt 5 ]]; then
  ask_user
fi

# ----------------------------
# 23:30 → Second popup
# ----------------------------
if [[ "$HOUR" == "22" && "$MIN" -ge 30 && "$MIN" -lt 35 ]]; then
  ask_user
fi

