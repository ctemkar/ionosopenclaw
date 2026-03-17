#!/bin/bash

# Exit on error
set -e

echo "🚀 Deploying to alpha.lovehappyhours.com..."
echo ""

# Single SSH session with all commands
ssh alpha.lovehappyhours.com "
    echo 'Creating directory...'
    mkdir -p /var/www/html
    
    echo 'Changing to temp directory...'
    cd /tmp
    
    echo 'Waiting for file transfer...'
"

# rsync will ask for password once
rsync -avz deploy_package/website_files/ alpha.lovehappyhours.com:/var/www/html/

# Final commands in one SSH session
ssh alpha.lovehappyhours.com "
    echo 'Setting permissions...'
    chmod -R 755 /var/www/html/
    
    echo 'Restarting nginx...'
    sudo systemctl restart nginx
    
    echo 'Checking deployment...'
    echo 'Files deployed:'
    ls -la /var/www/html/*.html /var/www/html/*.js 2>/dev/null | wc -l
    echo ' files total'
    
    echo '✅ Deployment complete on server!'
"

echo ""
echo "🌐 Website: https://alpha.lovehappyhours.com/"
echo "🔄 Changes may take a few minutes to appear due to caching."