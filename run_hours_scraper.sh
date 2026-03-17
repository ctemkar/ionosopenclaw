#!/bin/bash

# Business Hours Scraper Runner
# Can be run manually or via cron

LOG_FILE="/root/.openclaw/workspace-bot1/scrape_hours.log"
SCRIPT_DIR="/root/.openclaw/workspace-bot1"

echo "=========================================" >> "$LOG_FILE"
echo "Scraper started at: $(date)" >> "$LOG_FILE"
echo "=========================================" >> "$LOG_FILE"

# Run the Python scraper
cd "$SCRIPT_DIR"
python3 scrape_business_hours.py >> "$LOG_FILE" 2>&1

# Check if updates were made
if grep -q "Updated.*businesses with hours" "$LOG_FILE"; then
    echo "" >> "$LOG_FILE"
    echo "🚀 New hours data found! Deploying updates..." >> "$LOG_FILE"
    
    # Deploy the updated data
    cd "$SCRIPT_DIR"
    ./deploy_to_alpha.sh >> "$LOG_FILE" 2>&1
    
    echo "✅ Deployment complete at: $(date)" >> "$LOG_FILE"
else
    echo "" >> "$LOG_FILE"
    echo "ℹ️ No new hours data found. Skipping deployment." >> "$LOG_FILE"
fi

echo "=========================================" >> "$LOG_FILE"
echo "Scraper finished at: $(date)" >> "$LOG_FILE"
echo "=========================================" >> "$LOG_FILE"

# Also output to console
tail -20 "$LOG_FILE"