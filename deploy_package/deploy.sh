#!/bin/bash

# Simple deployment script for Happy Hours website
# Run this on the alpha.lovehappyhours.com server

set -e

echo "🚀 Starting Happy Hours website deployment"
echo "=========================================="

# Configuration
BACKUP_DIR="/var/www/backups"
WEB_ROOT="/var/www/html"
DEPLOY_DIR="$(dirname "$0")/website_files"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}❌ Please run as root (sudo)$NC"
    exit 1
fi

# Step 1: Backup current website
echo -e "\n${YELLOW}Step 1: Creating backup of current website${NC}"
mkdir -p "$BACKUP_DIR"
if [ -d "$WEB_ROOT" ]; then
    BACKUP_FILE="$BACKUP_DIR/website_backup_$TIMESTAMP.tar.gz"
    tar -czf "$BACKUP_FILE" -C "$WEB_ROOT" .
    echo -e "${GREEN}✅ Backup created: $BACKUP_FILE${NC}"
    
    # List recent backups
    echo "Recent backups:"
    ls -lt "$BACKUP_DIR"/website_backup_*.tar.gz 2>/dev/null | head -5 || echo "No previous backups"
else
    echo -e "${YELLOW}⚠  Web root $WEB_ROOT doesn't exist${NC}"
fi

# Step 2: Deploy new files
echo -e "\n${YELLOW}Step 2: Deploying new website files${NC}"
if [ -d "$DEPLOY_DIR" ]; then
    echo "Cleaning web root..."
    rm -rf "$WEB_ROOT"/*
    
    echo "Copying new files..."
    cp -r "$DEPLOY_DIR"/* "$WEB_ROOT"/
    
    echo "Setting permissions..."
    chown -R www-data:www-data "$WEB_ROOT"
    chmod -R 755 "$WEB_ROOT"
    
    echo -e "${GREEN}✅ Files deployed to $WEB_ROOT${NC}"
else
    echo -e "${RED}❌ Deployment directory not found: $DEPLOY_DIR${NC}"
    exit 1
fi

# Step 3: Restart nginx
echo -e "\n${YELLOW}Step 3: Restarting nginx${NC}"
systemctl restart nginx
if systemctl is-active --quiet nginx; then
    echo -e "${GREEN}✅ nginx restarted successfully${NC}"
else
    echo -e "${RED}❌ nginx failed to restart${NC}"
    systemctl status nginx --no-pager | head -20
fi

# Step 4: Start Python server
echo -e "\n${YELLOW}Step 4: Starting Python server (port 5050)${NC}"
# Kill existing Python server
pkill -f "python.*serve.py" 2>/dev/null || true

# Start new Python server
cd "$WEB_ROOT"
if [ -f "serve.py" ]; then
    nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
    echo -e "${GREEN}✅ Python server started on port 5050${NC}"
    echo "Logs: /var/log/happyhours_python.log"
else
    echo -e "${YELLOW}⚠  serve.py not found, skipping Python server${NC}"
fi

# Step 5: Verification
echo -e "\n${YELLOW}Step 5: Verifying deployment${NC}"
echo "Checking nginx status..."
nginx -t 2>&1 | grep -q "successful" && echo -e "${GREEN}✅ nginx configuration test passed${NC}" || echo -e "${RED}❌ nginx configuration test failed${NC}"

echo "Checking website..."
if curl -s -o /dev/null -w "%{http_code}" http://localhost/ | grep -q "200"; then
    echo -e "${GREEN}✅ Website is responding${NC}"
else
    echo -e "${RED}❌ Website not responding${NC}"
fi

# Final message
echo -e "\n${GREEN}🎉 Deployment complete!${NC}"
echo ""
echo "🌐 Access URLs:"
echo "   • Main website: https://alpha.lovehappyhours.com"
echo "   • Python API:   http://alpha.lovehappyhours.com:5050"
echo ""
echo "📋 Next steps:"
echo "   1. Test the website in a browser"
echo "   2. Check for any errors"
echo "   3. Monitor logs if needed"
echo ""
echo "🔧 Log files:"
echo "   • nginx access: /var/log/nginx/access.log"
echo "   • nginx error:  /var/log/nginx/error.log"
echo "   • Python server: /var/log/happyhours_python.log"
echo ""
echo "🔄 Rollback:"
echo "   To rollback, use: sudo tar -xzf $BACKUP_FILE -C $WEB_ROOT/"