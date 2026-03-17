#!/bin/bash

echo "Force deploying updated files to alpha.lovehappyhours.com..."
echo ""

# Force deploy with checksum to ensure all files are updated
rsync -avz --checksum deploy_package/website_files/ alpha.lovehappyhours.com:/var/www/html/

echo ""
echo "Verifying deployment..."

# Check if files were updated
ssh alpha.lovehappyhours.com << 'EOF'
echo "Checking app.js for venue navigation..."
if grep -q 'window.location.href.*venue.html' /var/www/html/app.js; then
    echo "✓ app.js has venue navigation"
else
    echo "✗ app.js missing venue navigation"
fi

echo ""
echo "Checking venue.html exists..."
if [ -f /var/www/html/venue.html ]; then
    echo "✓ venue.html exists"
    echo "File size: $(stat -c%s /var/www/html/venue.html) bytes"
else
    echo "✗ venue.html missing"
fi

echo ""
echo "Current file timestamps:"
ls -la /var/www/html/{app.js,venue.html,data.js,index.html} | awk '{print $6" "$7" "$8" "$9}'
EOF