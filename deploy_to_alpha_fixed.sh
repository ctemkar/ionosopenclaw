#!/bin/bash

# Exit on error
set -e

echo "🚀 Deploying to alpha.lovehappyhours.com..."
echo ""

# Use SSH ControlMaster to reuse connections
CONTROL_PATH="$HOME/.ssh/control-%r@%h:%p"

# First connection - will ask for password once
ssh -o ControlMaster=yes -o ControlPersist=5m -o ControlPath="$CONTROL_PATH" \
    alpha.lovehappyhours.com "mkdir -p /var/www/html" || true

# Now rsync and other commands will reuse the connection
rsync -avz -e "ssh -o ControlPath=$CONTROL_PATH" \
    deploy_package/website_files/ \
    alpha.lovehappyhours.com:/var/www/html/

# Final commands using the same connection
ssh -o ControlPath="$CONTROL_PATH" alpha.lovehappyhours.com << 'EOF'
    echo "Setting permissions..."
    chmod -R 755 /var/www/html/
    
    echo "Restarting nginx..."
    sudo systemctl restart nginx
    
    echo "Checking nginx status..."
    sudo systemctl status nginx --no-pager | grep -E "(Active|Status)"
EOF

# Close the control connection
ssh -o ControlPath="$CONTROL_PATH" -O exit alpha.lovehappyhours.com 2>/dev/null || true

echo ""
echo "✅ Deployment complete!"
echo "🌐 Website: https://alpha.lovehappyhours.com/"