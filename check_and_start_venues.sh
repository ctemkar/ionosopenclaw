#!/bin/bash
# Script to check if venue addition script is running and start it if not

SCRIPT_NAME="add_venues_background.py"
LOG_FILE="venue_addition.log"
WORKSPACE_DIR="/root/.openclaw/workspace-bot1"

cd "$WORKSPACE_DIR"

# Check if script is already running
if ! pgrep -f "$SCRIPT_NAME" > /dev/null; then
    echo "$(date): $SCRIPT_NAME not running. Starting it..." >> "$LOG_FILE"
    python3 "$SCRIPT_NAME" >> "$LOG_FILE" 2>&1 &
    echo "$(date): Started $SCRIPT_NAME with PID $!" >> "$LOG_FILE"
else
    echo "$(date): $SCRIPT_NAME is already running" >> "$LOG_FILE"
fi