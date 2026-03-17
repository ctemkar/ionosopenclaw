#!/bin/bash

# Automated deployment script using SSH keys
# Usage: ./deploy_with_ssh.sh

set -e

echo "=== Starting automated deployment to alpha.lovehappyhours.com ==="
echo "================================================================="

# Configuration
SERVER="alpha"
WEB_ROOT="/var/www/html"
BACKUP_DIR="/var/www/html.backup.$(date +%Y%m%d_%H%M%S)"
LOCAL_FILES="/root/.openclaw/workspace-bot1/deploy_package/website_files"

# Check if local files exist
if [ ! -d "$LOCAL_FILES" ]; then
    echo "[ERROR] Local files not found at: $LOCAL_FILES"
    exit 1
fi

echo "[INFO] Local files: $LOCAL_FILES"
echo "[INFO] Target server: $SERVER"
echo "[INFO] Web root: $WEB_ROOT"

# Step 1: Create backup on server
echo ""
echo "1. Creating backup on server..."
ssh $SERVER "sudo cp -r $WEB_ROOT $BACKUP_DIR"
echo "   [OK] Backup created: $BACKUP_DIR"

# Step 2: Copy new files
echo ""
echo "2. Copying new files to server..."
scp -r $LOCAL_FILES/* $SERVER:$WEB_ROOT/
echo "   [OK] Files copied"

# Step 3: Set permissions
echo ""
echo "3. Setting permissions..."
ssh $SERVER "sudo chown -R www-data:www-data $WEB_ROOT/ && sudo chmod -R 755 $WEB_ROOT/"
echo "   [OK] Permissions set"

# Step 4: Restart nginx
echo ""
echo "4. Restarting nginx..."
ssh $SERVER "sudo systemctl restart nginx"
echo "   [OK] nginx restarted"

# Step 5: Start Python server
echo ""
echo "5. Starting Python server..."
ssh $SERVER "cd $WEB_ROOT && nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &"
echo "   [OK] Python server started on port 5050"

# Step 6: Verify deployment
echo ""
echo "6. Verifying deployment..."
echo "   Checking nginx status:"
ssh $SERVER "systemctl status nginx --no-pager | head -10"

echo ""
echo "   Checking Python server:"
ssh $SERVER "ps aux | grep -v grep | grep 'python3 serve.py'"

echo ""
echo "================================================================="
echo "[SUCCESS] Deployment completed successfully!"
echo ""
echo "=== Next steps ==="
echo "   1. Visit https://alpha.lovehappyhours.com"
echo "   2. Test all website features"
echo "   3. Check browser console for errors"
echo ""
echo "=== Rollback command (if needed) ==="
echo "   ssh $SERVER 'sudo rm -rf $WEB_ROOT/* && sudo cp -r $BACKUP_DIR/* $WEB_ROOT/ && sudo systemctl restart nginx'"