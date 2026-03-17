#!/bin/bash

echo "🔧 Setting up Business Hours Scraper"
echo ""

# Check if Python3 is installed
if ! command -v python3 &> /dev/null; then
    echo "Installing Python3..."
    apt-get update && apt-get install -y python3 python3-pip
fi

# Install required Python packages
echo "Installing Python packages..."
pip3 install beautifulsoup4 requests lxml

# Make the scraper executable
chmod +x /root/.openclaw/workspace-bot1/scrape_business_hours.py

# Create a test run
echo ""
echo "Testing scraper..."
python3 /root/.openclaw/workspace-bot1/scrape_business_hours.py

echo ""
echo "✅ Setup complete!"
echo ""
echo "To run manually:"
echo "  python3 /root/.openclaw/workspace-bot1/scrape_business_hours.py"
echo ""
echo "To set up as a cron job (runs daily at 2 AM):"
echo "  crontab -e"
echo "  Add: 0 2 * * * /usr/bin/python3 /root/.openclaw/workspace-bot1/scrape_business_hours.py"
echo ""
echo "Logs will be saved to: /root/.openclaw/workspace-bot1/scrape_hours.log"