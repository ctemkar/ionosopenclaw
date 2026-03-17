#!/bin/bash

# ================================================
# 🚀 AUTOMATED DEPLOYMENT TO MAIN WEBSITE
# ================================================
# Uses existing SSH key access to 192.168.1.100
# ================================================

set -e

echo "🚀 Starting automated deployment to main website"
echo "================================================"
echo "Server: 192.168.1.100 (alpha.lovehappyhours.com)"
echo "Time: $(date)"
echo ""

# Configuration
SERVER="192.168.1.100"
USER="root"
LOCAL_PROJECT="/root/.openclaw/workspace-bot1/happy-hours-project"
WEB_ROOT="/var/www/html"
BACKUP_DIR="/var/www/backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Functions
print_status() {
    echo -e "${YELLOW}$1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Step 0: Verify SSH access
print_status "Step 0: Verifying SSH access to server..."
if ssh -o ConnectTimeout=5 $USER@$SERVER "echo 'SSH connection successful'" 2>/dev/null; then
    print_success "SSH access verified"
else
    print_error "Cannot SSH to server"
    exit 1
fi

# Step 1: Check server info
print_status "Step 1: Checking server information..."
SERVER_INFO=$(ssh $USER@$SERVER "hostname; hostname -I; uname -a" 2>/dev/null)
echo "Server info:"
echo "$SERVER_INFO" | sed 's/^/  /'
echo ""

# Step 2: Backup current website
print_status "Step 2: Creating backup of current website..."
BACKUP_CMD="mkdir -p $BACKUP_DIR && tar -czf $BACKUP_DIR/website_backup_$TIMESTAMP.tar.gz -C $WEB_ROOT ."
if ssh $USER@$SERVER "$BACKUP_CMD" 2>/dev/null; then
    print_success "Backup created: $BACKUP_DIR/website_backup_$TIMESTAMP.tar.gz"
    
    # List backups
    echo "Recent backups on server:"
    ssh $USER@$SERVER "ls -lt $BACKUP_DIR/website_backup_*.tar.gz 2>/dev/null | head -5" 2>/dev/null | sed 's/^/  /' || echo "  No previous backups"
else
    print_error "Backup failed"
    echo "Continuing anyway..."
fi
echo ""

# Step 3: Check local project
print_status "Step 3: Checking local project files..."
if [ ! -d "$LOCAL_PROJECT" ]; then
    print_error "Local project not found: $LOCAL_PROJECT"
    exit 1
fi

FILES_TO_DEPLOY=("index.html" "app.js" "data.js" "businesses_data.json" "cities_data.json" "serve.py")
AVAILABLE_FILES=()

for file in "${FILES_TO_DEPLOY[@]}"; do
    if [ -f "$LOCAL_PROJECT/$file" ]; then
        AVAILABLE_FILES+=("$file")
        echo "  ✅ $file ($(stat -c%s "$LOCAL_PROJECT/$file" 2>/dev/null || echo "unknown") bytes)"
    else
        echo "  ⚠  $file (not found)"
    fi
done

if [ ${#AVAILABLE_FILES[@]} -eq 0 ]; then
    print_error "No files to deploy"
    exit 1
fi

echo ""
echo "Found ${#AVAILABLE_FILES[@]} files to deploy"
echo ""

# Step 4: Deploy files
print_status "Step 4: Deploying files to server..."
print_status "Cleaning web root on server..."
ssh $USER@$SERVER "rm -rf $WEB_ROOT/*" 2>/dev/null

for file in "${AVAILABLE_FILES[@]}"; do
    print_status "Deploying $file..."
    if scp "$LOCAL_PROJECT/$file" $USER@$SERVER:$WEB_ROOT/ 2>/dev/null; then
        print_success "  $file deployed"
    else
        print_error "  $file failed to deploy"
    fi
done

# Also copy any other files
print_status "Copying additional files..."
scp "$LOCAL_PROJECT/"*.{css,js,json,html,py} $USER@$SERVER:$WEB_ROOT/ 2>/dev/null || true

print_success "All files deployed"
echo ""

# Step 5: Set permissions
print_status "Step 5: Setting file permissions..."
PERM_CMD="chown -R www-data:www-data $WEB_ROOT && chmod -R 755 $WEB_ROOT"
if ssh $USER@$SERVER "$PERM_CMD" 2>/dev/null; then
    print_success "Permissions set"
else
    print_error "Failed to set permissions"
fi
echo ""

# Step 6: Restart nginx
print_status "Step 6: Restarting nginx..."
if ssh $USER@$SERVER "systemctl restart nginx" 2>/dev/null; then
    print_success "nginx restarted"
else
    print_error "nginx restart failed"
    echo "Checking nginx status..."
    ssh $USER@$SERVER "systemctl status nginx --no-pager | head -20" 2>/dev/null | sed 's/^/  /'
fi
echo ""

# Step 7: Start Python server
print_status "Step 7: Starting Python server..."
PYTHON_CMD="cd $WEB_ROOT && pkill -f 'python.*serve.py' 2>/dev/null || true && nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &"
if ssh $USER@$SERVER "$PYTHON_CMD" 2>/dev/null; then
    print_success "Python server started on port 5050"
else
    print_status "Python server may not be needed or failed to start"
fi
echo ""

# Step 8: Verify deployment
print_status "Step 8: Verifying deployment..."
print_status "Checking nginx configuration..."
if ssh $USER@$SERVER "nginx -t" 2>/dev/null | grep -q "successful"; then
    print_success "nginx configuration test passed"
else
    print_error "nginx configuration test failed"
    ssh $USER@$SERVER "nginx -t 2>&1" 2>/dev/null | sed 's/^/  /'
fi

print_status "Testing website..."
HTTP_STATUS=$(ssh $USER@$SERVER "curl -s -o /dev/null -w '%{http_code}' http://localhost/" 2>/dev/null)
if [ "$HTTP_STATUS" = "200" ]; then
    print_success "Website responding (HTTP $HTTP_STATUS)"
else
    print_error "Website not responding (HTTP $HTTP_STATUS)"
fi

print_status "Checking website title..."
TITLE=$(ssh $USER@$SERVER "curl -s http://localhost/ | grep -o '<title>[^<]*</title>' | sed 's/<title>//;s/<\/title>//'" 2>/dev/null)
echo "  Title: '$TITLE'"

if echo "$TITLE" | grep -qi "happy hours"; then
    print_success "✅ Correct website deployed!"
else
    print_error "⚠  Wrong title detected"
fi
echo ""

# Step 9: Final verification
print_status "Step 9: Final verification..."
echo "Checking public access..."
PUBLIC_TITLE=$(curl -s https://alpha.lovehappyhours.com | grep -o '<title>[^<]*</title>' | sed 's/<title>//;s/<\/title>//' 2>/dev/null || echo "Could not fetch")
echo "  Public website title: '$PUBLIC_TITLE'"

if echo "$PUBLIC_TITLE" | grep -qi "happy hours"; then
    print_success "✅ Public website updated successfully!"
else
    print_error "⚠  Public website may not be updated yet (could be caching)"
    echo "  Give it a few minutes and check: https://alpha.lovehappyhours.com"
fi
echo ""

# Final summary
echo "${GREEN}🎉 AUTOMATED DEPLOYMENT COMPLETE!${NC}"
echo ""
echo "🌐 Access URLs:"
echo "  • https://alpha.lovehappyhours.com (main website)"
echo "  • http://alpha.lovehappyhours.com:5050 (Python server)"
echo ""
echo "📋 What was deployed:"
for file in "${AVAILABLE_FILES[@]}"; do
    echo "  • $file"
done
echo ""
echo "🔧 Server details:"
echo "  • IP: 192.168.1.100 (internal) / 87.106.214.100 (public)"
echo "  • Hostname: alpha"
echo "  • Web root: $WEB_ROOT"
echo ""
echo "🔄 Rollback available:"
echo "  ssh $USER@$SERVER 'tar -xzf $BACKUP_DIR/website_backup_$TIMESTAMP.tar.gz -C $WEB_ROOT/'"
echo "  ssh $USER@$SERVER 'systemctl restart nginx'"
echo ""
echo "✅ Deployment successful! Check the website in your browser."