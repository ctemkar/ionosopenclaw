#!/bin/bash

# ================================================
# 🚀 REMOTE DEPLOYMENT SCRIPT
# ================================================
# Run this script ON THE SERVER (alpha.lovehappyhours.com)
# to deploy the Happy Hours website
# ================================================

set -e

echo "🚀 Happy Hours Website Deployment"
echo "================================="
echo ""
echo "This script will:"
echo "1. Backup the current website"
echo "2. Deploy the new Happy Hours website"
echo "3. Restart web services"
echo ""
echo "Running on: $(hostname)"
echo "Date: $(date)"
echo ""

# Configuration
WEB_ROOT="/var/www/html"
BACKUP_DIR="/var/www/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
GIT_REPO="https://github.com/yourusername/happy-hours.git"  # Update with your repo
LOCAL_SOURCE="/root/happy-hours-project"  # Where files are locally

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

# Function to print status
print_status() {
    echo -e "${YELLOW}$1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Step 1: Backup current website
print_status "Step 1: Creating backup of current website..."
mkdir -p "$BACKUP_DIR"
if [ -d "$WEB_ROOT" ]; then
    BACKUP_FILE="$BACKUP_DIR/website_backup_$TIMESTAMP.tar.gz"
    tar -czf "$BACKUP_FILE" -C "$WEB_ROOT" .
    print_success "Backup created: $BACKUP_FILE"
    
    # Show backup size
    BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    echo "Backup size: $BACKUP_SIZE"
    
    # List recent backups
    echo "Recent backups:"
    ls -lt "$BACKUP_DIR"/website_backup_*.tar.gz 2>/dev/null | head -5 || echo "No previous backups"
else
    print_error "Web root $WEB_ROOT doesn't exist"
    exit 1
fi

# Step 2: Check for source files
print_status "Step 2: Looking for source files..."
SOURCE_FOUND=false

# Check multiple possible locations
SOURCE_LOCATIONS=(
    "/root/happy-hours-project"
    "/home/ubuntu/happy-hours-project"
    "/var/tmp/happy-hours-project"
    "$(pwd)"
)

for location in "${SOURCE_LOCATIONS[@]}"; do
    if [ -d "$location" ] && [ -f "$location/index.html" ]; then
        LOCAL_SOURCE="$location"
        print_success "Found source files at: $LOCAL_SOURCE"
        SOURCE_FOUND=true
        break
    fi
done

if [ "$SOURCE_FOUND" = false ]; then
    print_error "No source files found!"
    echo ""
    echo "Please upload your website files to one of these locations:"
    for location in "${SOURCE_LOCATIONS[@]}"; do
        echo "  • $location"
    done
    echo ""
    echo "Or clone from GitHub:"
    echo "  git clone $GIT_REPO /tmp/happy-hours"
    echo "  LOCAL_SOURCE=/tmp/happy-hours"
    echo ""
    read -p "Enter path to website files: " LOCAL_SOURCE
    
    if [ ! -d "$LOCAL_SOURCE" ] || [ ! -f "$LOCAL_SOURCE/index.html" ]; then
        print_error "Invalid source directory"
        exit 1
    fi
fi

# Step 3: Deploy files
print_status "Step 3: Deploying files..."
echo "Source: $LOCAL_SOURCE"
echo "Destination: $WEB_ROOT"

# List files to deploy
echo "Files to deploy:"
find "$LOCAL_SOURCE" -maxdepth 1 -type f -name "*.html" -o -name "*.js" -o -name "*.json" -o -name "*.py" -o -name "*.css" | xargs -I {} basename {} | sort

read -p "Continue with deployment? (y/N): " CONFIRM
if [[ ! $CONFIRM =~ ^[Yy]$ ]]; then
    echo "Deployment cancelled"
    exit 0
fi

# Clean web root (keep backup safe)
print_status "Cleaning web root..."
rm -rf "$WEB_ROOT"/*

# Copy files
print_status "Copying files..."
cp -r "$LOCAL_SOURCE"/* "$WEB_ROOT"/

# Set permissions
print_status "Setting permissions..."
chown -R www-data:www-data "$WEB_ROOT"
chmod -R 755 "$WEB_ROOT"

print_success "Files deployed successfully"

# Step 4: Restart nginx
print_status "Step 4: Restarting nginx..."
systemctl restart nginx
if systemctl is-active --quiet nginx; then
    print_success "nginx restarted successfully"
else
    print_error "nginx failed to restart"
    systemctl status nginx --no-pager | head -20
fi

# Step 5: Start Python server (if needed)
print_status "Step 5: Setting up Python server..."
if [ -f "$WEB_ROOT/serve.py" ]; then
    # Kill existing Python server
    pkill -f "python.*serve.py" 2>/dev/null || true
    
    # Start new Python server
    cd "$WEB_ROOT"
    nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
    print_success "Python server started on port 5050"
    echo "Logs: /var/log/happyhours_python.log"
else
    print_status "No serve.py found, skipping Python server"
fi

# Step 6: Verify deployment
print_status "Step 6: Verifying deployment..."
echo "Testing nginx configuration..."
nginx -t 2>&1 | grep -q "successful" && print_success "nginx configuration test passed" || print_error "nginx configuration test failed"

echo "Testing website..."
if curl -s -o /dev/null -w "%{http_code}" http://localhost/ | grep -q "200"; then
    print_success "Website is responding"
else
    print_error "Website not responding"
    echo "Checking nginx error log..."
    tail -5 /var/log/nginx/error.log 2>/dev/null || echo "No error log found"
fi

# Step 7: Show website info
print_status "Step 7: Website information..."
WEBSITE_TITLE=$(curl -s http://localhost/ | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//')
echo "Website title: '$WEBSITE_TITLE'"

SERVER_HEADER=$(curl -s -I http://localhost/ | grep -i "server:" | head -1)
echo "Server: $SERVER_HEADER"

# Final summary
echo ""
echo "${GREEN}🎉 DEPLOYMENT COMPLETE!${NC}"
echo ""
echo "🌐 Access URLs:"
echo "   • https://alpha.lovehappyhours.com"
echo "   • http://alpha.lovehappyhours.com:5050 (Python server)"
echo ""
echo "📋 Verification steps:"
echo "   1. Open https://alpha.lovehappyhours.com in a browser"
echo "   2. Check that all features work"
echo "   3. Test search and filter functionality"
echo "   4. Verify mobile responsiveness"
echo ""
echo "🔧 Log files:"
echo "   • nginx access: /var/log/nginx/access.log"
echo "   • nginx error:  /var/log/nginx/error.log"
echo "   • Python server: /var/log/happyhours_python.log"
echo ""
echo "🔄 Rollback instructions:"
echo "   sudo tar -xzf $BACKUP_FILE -C $WEB_ROOT/"
echo "   sudo systemctl restart nginx"
echo ""
echo "📞 Need help? Check logs above or contact support."