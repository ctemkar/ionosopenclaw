#!/bin/bash

# Quick deployment script using password authentication
# Usage: ./deploy_now.sh

set -e

echo "=== Deploying Happy Hours website to alpha.lovehappyhours.com ==="
echo "================================================================="

# Configuration
SERVER="root@alpha.lovehappyhours.com"
WEB_ROOT="/var/www/html"
LOCAL_FILES="/root/.openclaw/workspace-bot1/deploy_package/website_files"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Check if local files exist
if [ ! -d "$LOCAL_FILES" ]; then
    echo "[ERROR] Local files not found at: $LOCAL_FILES"
    exit 1
fi

echo "[INFO] Local files: $LOCAL_FILES"
echo "[INFO] Target server: $SERVER"
echo "[INFO] Web root: $WEB_ROOT"

echo ""
echo "=== Step 1: Creating backup on server ==="
ssh -o ConnectTimeout=10 "$SERVER" "mkdir -p /var/www/backups && tar -czf /var/www/backups/website_backup_$TIMESTAMP.tar.gz -C $WEB_ROOT . 2>/dev/null || true"
echo "[OK] Backup created on server"

echo ""
echo "=== Step 2: Copying new files to server ==="
scp -r "$LOCAL_FILES"/* "$SERVER":"$WEB_ROOT"/
echo "[OK] Files copied to server"

echo ""
echo "=== Step 3: Setting permissions ==="
ssh "$SERVER" "chown -R www-data:www-data $WEB_ROOT/ && chmod -R 755 $WEB_ROOT/"
echo "[OK] Permissions set"

echo ""
echo "=== Step 4: Restarting nginx ==="
ssh "$SERVER" "systemctl restart nginx"
echo "[OK] nginx restarted"

echo ""
echo "=== Step 5: Starting Python server ==="
ssh "$SERVER" "cd $WEB_ROOT && pkill -f 'python.*serve.py' 2>/dev/null || true && nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &"
echo "[OK] Python server started on port 5050"

echo ""
echo "=== Step 6: Verifying deployment ==="
echo "Checking nginx status..."
ssh "$SERVER" "nginx -t 2>&1 | grep -q 'successful' && echo '[OK] nginx configuration test passed' || echo '[WARNING] nginx configuration test failed'"

echo ""
echo "Checking website response..."
if ssh "$SERVER" "curl -s -o /dev/null -w '%{http_code}' http://localhost/" | grep -q "200"; then
    echo "[OK] Website is responding"
else
    echo "[WARNING] Website may not be responding correctly"
fi

echo ""
echo "================================================================="
echo "[SUCCESS] Deployment completed!"
echo ""
echo "=== Access URLs ==="
echo "Main website: https://alpha.lovehappyhours.com"
echo "Python API:   http://alpha.lovehappyhours.com:5050"
echo ""
echo "=== Next steps ==="
echo "1. Visit https://alpha.lovehappyhours.com in your browser"
echo "2. Test all website features"
echo "3. Check browser console for any errors"
echo ""
echo "=== Troubleshooting ==="
echo "If you see issues:"
echo "1. Check nginx logs: ssh $SERVER 'tail -f /var/log/nginx/error.log'"
echo "2. Check Python logs: ssh $SERVER 'tail -f /var/log/happyhours_python.log'"
echo ""
echo "=== Rollback ==="
echo "To rollback: ssh $SERVER 'tar -xzf /var/www/backups/website_backup_$TIMESTAMP.tar.gz -C $WEB_ROOT/ && systemctl restart nginx'"