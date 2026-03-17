#!/bin/bash

echo "Verifying deployment to alpha.lovehappyhours.com..."
echo ""

# Check if we can SSH to the server
echo "1. Testing SSH connection..."
ssh -o ConnectTimeout=5 -o BatchMode=yes alpha.lovehappyhours.com "echo '✓ SSH connection successful'" 2>/dev/null || {
    echo "✗ SSH connection failed"
    exit 1
}

echo ""
echo "2. Checking deployed files on server..."

# Check if venue.html exists on server
echo "   - Checking venue.html..."
ssh alpha.lovehappyhours.com "if [ -f /var/www/html/venue.html ]; then echo '    ✓ venue.html exists'; else echo '    ✗ venue.html missing'; fi"

# Check app.js modification
echo "   - Checking app.js for venue navigation..."
ssh alpha.lovehappyhours.com "if grep -q 'venue.html?id=' /var/www/html/app.js; then echo '    ✓ app.js has venue navigation'; else echo '    ✗ app.js missing venue navigation'; fi"

# Check file sizes
echo ""
echo "3. File sizes on server:"
ssh alpha.lovehappyhours.com "ls -lh /var/www/html/{index.html,app.js,venue.html,data.js} 2>/dev/null | awk '{print \"    \"\$0}'"

echo ""
echo "4. Testing website accessibility..."
echo "   - Main page: https://alpha.lovehappyhours.com/"
echo "   - Venue page example: https://alpha.lovehappyhours.com/venue.html?id=00e12267-9822-4d32-8bc8-5d1925f90b12"
echo ""
echo "Note: It might take a few minutes for changes to propagate due to caching."