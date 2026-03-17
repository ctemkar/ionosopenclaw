#!/bin/bash

# Exit on error
set -e

echo "🚀 DEPLOYING WITHOUT PASSWORDS!"
echo "================================"

# Use SSH alias from config
SERVER="alpha"  # From ~/.ssh/config
WEB_ROOT="/var/www/html"
BACKUP_DIR="/var/www/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Color functions
green() { echo -e "\033[0;32m$1\033[0m"; }
yellow() { echo -e "\033[1;33m$1\033[0m"; }
red() { echo -e "\033[0;31m$1\033[0m"; }
blue() { echo -e "\033[0;34m$1\033[0m"; }

# Check SSH connection
blue "🔍 Testing SSH connection..."
if ssh "$SERVER" "echo 'SSH connection OK'"; then
    green "✅ SSH connection successful (no password needed!)"
else
    red "❌ SSH connection failed"
    echo "Run ./setup_ssh_keys.sh first to set up passwordless login"
    exit 1
fi

# Create backup
blue "💾 Creating backup..."
BACKUP_NAME="website_backup_${TIMESTAMP}.tar.gz"
ssh "$SERVER" "
    mkdir -p '$BACKUP_DIR'
    cd '$WEB_ROOT'
    tar -czf '$BACKUP_DIR/$BACKUP_NAME' . 2>/dev/null || true
    echo 'Backup created: $BACKUP_DIR/$BACKUP_NAME'
    ls -lh '$BACKUP_DIR/$BACKUP_NAME'
"

# Deploy files
blue "📤 Deploying files..."
rsync -avz --progress \
    --exclude='*.log' \
    --exclude='*.tmp' \
    deploy_package/website_files/ \
    "$SERVER:$WEB_ROOT/"

# Set permissions
blue "🔧 Setting permissions..."
ssh "$SERVER" "
    chmod -R 755 '$WEB_ROOT'
    chown -R www-data:www-data '$WEB_ROOT' 2>/dev/null || true
    echo 'Permissions set'
"

# Restart web server
blue "🔄 Restarting web server..."
ssh "$SERVER" "
    # Try to restart nginx or apache
    if systemctl restart nginx 2>/dev/null; then
        echo '✅ nginx restarted'
        systemctl status nginx --no-pager | grep -E '(Active|Status)'
    elif systemctl restart apache2 2>/dev/null; then
        echo '✅ apache2 restarted'
        systemctl status apache2 --no-pager | grep -E '(Active|Status)'
    else
        echo '⚠️  Could not detect web server, skipping restart'
    fi
"

# Verify deployment
blue "✅ Verifying deployment..."
ssh "$SERVER" "
    echo 'Files deployed:'
    ls -la '$WEB_ROOT/'*.{html,js,css} 2>/dev/null | wc -l
    echo 'Total size:'
    du -sh '$WEB_ROOT'
    
    echo ''
    echo 'Checking key files:'
    for file in index.html app.js venue.html data.js; do
        if [ -f '$WEB_ROOT/\$file' ]; then
            echo '  ✅ '"\$file"' exists'
        else
            echo '  ❌ '"\$file"' missing'
        fi
    done
"

green "========================================"
green "🎉 DEPLOYMENT COMPLETE - NO PASSWORDS!"
green "🌐 Website: https://alpha.lovehappyhours.com/"
green "========================================"
echo ""
yellow "Note: Changes may take a few minutes to appear due to caching."
yellow "      Press Ctrl+F5 to hard refresh your browser."