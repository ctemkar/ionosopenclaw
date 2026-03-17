#!/bin/bash

# ================================================
# 🔍 CHECK ALPHA SERVER STATUS
# ================================================
# Quick check of the alpha.lovehappyhours.com server
# ================================================

SERVER_IP="alpha.lovehappyhours.com"

echo "🔍 Checking status of alpha.lovehappyhours.com"
echo "=============================================="
echo ""

# Check DNS resolution
echo "1. DNS Resolution:"
nslookup $SERVER_IP 2>/dev/null | grep "Address:" | tail -1
echo ""

# Check HTTP services
echo "2. HTTP Services:"
echo "   HTTPS (port 443):"
HTTPS_STATUS=$(curl -s -o /dev/null -w "%{http_code} %{size_download} bytes" -I https://$SERVER_IP/ 2>/dev/null)
echo "   • Status: $HTTPS_STATUS"

echo "   HTTP redirect (port 80):"
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" -L http://$SERVER_IP/ 2>/dev/null)
echo "   • Redirects to HTTPS: $HTTP_STATUS"

echo "   Port 5050 (Python):"
PYTHON_STATUS=$(curl -s -o /dev/null -w "%{http_code} %{size_download} bytes" -I http://$SERVER_IP:5050/ 2>/dev/null)
echo "   • Status: $PYTHON_STATUS"
echo ""

# Check website content
echo "3. Website Content:"
TITLE=$(curl -s https://$SERVER_IP/ | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//')
echo "   • Title: '$TITLE'"

SERVER_HEADER=$(curl -s -I https://$SERVER_IP/ | grep -i "server:" | head -1)
echo "   • Server: $SERVER_HEADER"
echo ""

# Check key files
echo "4. Key Files (HTTPS):"
FILES=("index.html" "app.js" "data.js")
for file in "${FILES[@]}"; do
    SIZE=$(curl -s -o /dev/null -w "%{size_download}" "https://$SERVER_IP/$file" 2>/dev/null)
    if [ "$SIZE" -gt 0 ] 2>/dev/null; then
        echo "   • $file: ✅ ${SIZE} bytes"
    else
        echo "   • $file: ❌ Not found"
    fi
done
echo ""

# Check Python server content
echo "5. Python Server (port 5050):"
PYTHON_TITLE=$(curl -s http://$SERVER_IP:5050/ | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//' 2>/dev/null || echo "Could not fetch")
echo "   • Title: '$PYTHON_TITLE'"
echo ""

# Summary
echo "📊 SUMMARY:"
echo "=========="
if [[ "$HTTPS_STATUS" == "200"* ]]; then
    echo "✅ Main website (HTTPS) is running"
else
    echo "❌ Main website (HTTPS) has issues"
fi

if [[ "$PYTHON_STATUS" == "200"* ]]; then
    echo "✅ Python server (port 5050) is running"
else
    echo "⚠  Python server (port 5050) may not be running (optional)"
fi

echo ""
echo "🌐 URLs:"
echo "   • https://$SERVER_IP (main website)"
echo "   • http://$SERVER_IP:5050 (Python API server)"
echo "   • http://$SERVER_IP (redirects to HTTPS)"