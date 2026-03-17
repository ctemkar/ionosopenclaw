#!/bin/bash

echo "=== WEBSITE UPDATE VERIFICATION ==="
echo ""

# Check if website is accessible
echo "1. Checking website accessibility..."
STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost/)
if [ "$STATUS" = "200" ]; then
    echo "   ✅ Website is accessible (HTTP $STATUS)"
else
    echo "   ❌ Website not accessible (HTTP $STATUS)"
    exit 1
fi

echo ""
echo "2. Checking for test header..."
HEADER_CHECK=$(curl -s http://localhost/ | grep -c "TEST UPDATE")
if [ "$HEADER_CHECK" -gt 0 ]; then
    echo "   ✅ Test header found!"
    
    # Extract the timestamp
    TIMESTAMP=$(curl -s http://localhost/ | grep -o "TEST UPDATE.*UTC")
    echo "   📅 Header says: $TIMESTAMP"
else
    echo "   ❌ Test header NOT found - update may not have deployed"
fi

echo ""
echo "3. Checking CSS for test styles..."
CSS_CHECK=$(curl -s http://localhost/style.css | grep -c "test-header")
if [ "$CSS_CHECK" -gt 0 ]; then
    echo "   ✅ Test CSS styles found"
else
    echo "   ⚠️  Test CSS styles not found (inline styles may be used)"
fi

echo ""
echo "4. Quick visual check of page structure..."
echo "   Title: $(curl -s http://localhost/ | grep -o '<title>[^<]*</title>' | sed 's/<[^>]*>//g')"
echo "   Test header present: $(if curl -s http://localhost/ | grep -q 'test-header'; then echo "Yes"; else echo "No"; fi)"

echo ""
echo "=== HOW TO VERIFY MANUALLY ==="
echo "1. Open browser and go to: http://localhost/"
echo "2. Look for orange banner at top saying: 'TEST UPDATE - Website last updated: 2026-03-17 11:12 UTC'"
echo "3. The banner should have crab emojis: 🦀 TEST UPDATE ... 🦀"
echo "4. Banner should be clickable (changes color on hover)"
echo ""
echo "=== TO UPDATE AGAIN ==="
echo "1. Edit files in: /root/.openclaw/workspace-bot1/deploy_package/website_files/"
echo "2. Run: cd /root/.openclaw/workspace-bot1/deploy_package && bash deploy.sh"
echo "3. Verify with: bash /root/.openclaw/workspace-bot1/verify_update.sh"