#!/bin/bash

echo "⏰ Setting up Business Hours Scraper Cron Job"
echo ""

CRON_JOB="0 2 * * * /root/.openclaw/workspace-bot1/run_hours_scraper.sh"
CRON_FILE="/tmp/cron_jobs"

# Check if the cron job already exists
if crontab -l 2>/dev/null | grep -q "run_hours_scraper.sh"; then
    echo "⚠️  Cron job already exists. Updating..."
    # Remove existing job
    crontab -l 2>/dev/null | grep -v "run_hours_scraper.sh" > "$CRON_FILE"
else
    crontab -l 2>/dev/null > "$CRON_FILE" 2>/dev/null || true
fi

# Add the new cron job
echo "$CRON_JOB" >> "$CRON_FILE"

# Install the new crontab
crontab "$CRON_FILE"
rm -f "$CRON_FILE"

echo "✅ Cron job installed:"
echo "   Schedule: Daily at 2:00 AM UTC"
echo "   Command: $CRON_JOB"
echo "   Log file: /root/.openclaw/workspace-bot1/scrape_hours.log"
echo ""
echo "Current crontab:"
crontab -l 2>/dev/null || echo "No cron jobs found"
echo ""
echo "To run manually: ./run_hours_scraper.sh"
echo "To view logs: tail -f /root/.openclaw/workspace-bot1/scrape_hours.log"