#!/bin/bash

# Script to update the test timestamp on the website
# Use this to verify deployment is working

TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M UTC")
echo "Updating test header timestamp to: $TIMESTAMP"

# Update the HTML file
sed -i "s/TEST UPDATE - Website last updated: [0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\} [0-9]\{2\}:[0-9]\{2\} UTC/TEST UPDATE - Website last updated: $TIMESTAMP/" /root/.openclaw/workspace-bot1/deploy_package/website_files/index.html

echo "Updated index.html"
echo ""

# Deploy the changes
echo "Deploying changes..."
cd /root/.openclaw/workspace-bot1/deploy_package && bash deploy.sh

echo ""
echo "Verifying update..."
sleep 2
curl -s http://localhost/ | grep -o "TEST UPDATE.*UTC"

echo ""
echo "✅ Done! Refresh your browser to see the new timestamp."