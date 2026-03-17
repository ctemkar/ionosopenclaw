#!/bin/bash
# Script to check status of venue addition

echo "=== Venue Addition Status ==="
echo "Current time: $(date)"
echo ""

# Check if script is running
if pgrep -f "add_venues_background.py" > /dev/null; then
    echo "✅ Venue addition script is RUNNING"
    echo "Process info:"
    ps aux | grep "add_venues_background.py" | grep -v grep
else
    echo "❌ Venue addition script is NOT RUNNING"
fi

echo ""
echo "=== Recent Log Output ==="
tail -10 venue_addition.log 2>/dev/null || echo "No log file found"

echo ""
echo "=== Current Venue Counts ==="
echo "Bangkok: $(curl -s "https://alpha.lovehappyhours.com/api/venues?city=Bangkok" 2>/dev/null | python3 -c "import sys, json; data=json.load(sys.stdin); print(len(data))" 2>/dev/null || echo "Error checking") venues"
echo "Mumbai: $(curl -s "https://alpha.lovehappyhours.com/api/venues?city=Mumbai" 2>/dev/null | python3 -c "import sys, json; data=json.load(sys.stdin); print(len(data))" 2>/dev/null || echo "Error checking") venues"