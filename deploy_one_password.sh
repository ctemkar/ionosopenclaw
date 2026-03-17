#!/bin/bash

# Temporary solution: Ask for password once, use it for all commands
# WARNING: Less secure than SSH keys, but convenient for now

echo "🔐 Enter server password (will be used for all SSH commands):"
read -s PASSWORD
echo ""

SERVER="alpha.lovehappyhours.com"
USER="root"
WEB_ROOT="/var/www/html"

# Function to run SSH with password
ssh_with_pass() {
    sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USER@$SERVER" "$@"
}

# Function for rsync with password
rsync_with_pass() {
    sshpass -p "$PASSWORD" rsync -avz -e "ssh -o StrictHostKeyChecking=no" "$@"
}

echo "🚀 Starting deployment with single password entry..."
echo ""

# Test connection
echo "Testing connection..."
if ssh_with_pass "echo 'Connected!'"; then
    echo "✅ Connection successful"
else
    echo "❌ Connection failed"
    exit 1
fi

# Create directory
echo "Creating directory..."
ssh_with_pass "mkdir -p '$WEB_ROOT'"

# Deploy files
echo "Deploying files..."
rsync_with_pass deploy_package/website_files/ "$USER@$SERVER:$WEB_ROOT/"

# Set permissions
echo "Setting permissions..."
ssh_with_pass "chmod -R 755 '$WEB_ROOT'"

# Restart web server
echo "Restarting web server..."
ssh_with_pass "
    if systemctl restart nginx 2>/dev/null; then
        echo 'nginx restarted'
    elif systemctl restart apache2 2>/dev/null; then
        echo 'apache2 restarted'
    else
        echo 'Web server restart skipped'
    fi
"

echo ""
echo "✅ Deployment complete!"
echo "🌐 https://alpha.lovehappyhours.com/"

# Clear password from memory
unset PASSWORD