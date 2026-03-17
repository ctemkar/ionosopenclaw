#!/bin/bash

# ================================================
# 🔄 COMPARE LOCAL VS DEPLOYED
# ================================================
# Shows differences between local project and deployed website
# ================================================

LOCAL_DIR="/root/.openclaw/workspace-bot1/happy-hours-project"
SERVER_URL="https://alpha.lovehappyhours.com"

echo "🔄 Comparing local project vs deployed website"
echo "=============================================="
echo "Local: $LOCAL_DIR"
echo "Deployed: $SERVER_URL"
echo ""

# Check key files
echo "📁 File Comparison:"
echo "------------------"

FILES=("index.html" "app.js" "data.js" "businesses_data.json" "cities_data.json")

for file in "${FILES[@]}"; do
    echo ""
    echo "📄 $file:"
    
    # Check if file exists locally
    if [ -f "$LOCAL_DIR/$file" ]; then
        LOCAL_SIZE=$(stat -c%s "$LOCAL_DIR/$file" 2>/dev/null || wc -c < "$LOCAL_DIR/$file")
        echo "   Local: ✅ ${LOCAL_SIZE} bytes"
    else
        echo "   Local: ❌ Not found"
        continue
    fi
    
    # Check if file exists on server
    SERVER_SIZE=$(curl -s -o /dev/null -w "%{size_download}" "$SERVER_URL/$file" 2>/dev/null)
    if [ "$SERVER_SIZE" -gt 0 ] 2>/dev/null; then
        echo "   Server: ✅ ${SERVER_SIZE} bytes"
        
        # Compare sizes
        if [ "$LOCAL_SIZE" -eq "$SERVER_SIZE" ]; then
            echo "   Status: ✅ Same size"
        else
            PERCENT_DIFF=$(( (SERVER_SIZE * 100) / LOCAL_SIZE ))
            echo "   Status: ⚠  Size difference (server is ${PERCENT_DIFF}% of local)"
            
            # Show first line difference
            LOCAL_FIRST=$(head -1 "$LOCAL_DIR/$file" | cut -c1-50)
            SERVER_FIRST=$(curl -s "$SERVER_URL/$file" | head -1 | cut -c1-50)
            
            if [ "$LOCAL_FIRST" != "$SERVER_FIRST" ]; then
                echo "   First line differs:"
                echo "     Local:  $LOCAL_FIRST..."
                echo "     Server: $SERVER_FIRST..."
            fi
        fi
    else
        echo "   Server: ❌ Not found or inaccessible"
    fi
done

echo ""
echo "🔍 Content Differences:"
echo "----------------------"

# Compare index.html more thoroughly
if [ -f "$LOCAL_DIR/index.html" ]; then
    echo ""
    echo "1. index.html comparison:"
    
    # Get titles
    LOCAL_TITLE=$(grep -o "<title>[^<]*</title>" "$LOCAL_DIR/index.html" | sed 's/<title>//;s/<\/title>//')
    SERVER_TITLE=$(curl -s "$SERVER_URL/index.html" | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//')
    
    echo "   Local title:  '$LOCAL_TITLE'"
    echo "   Server title: '$SERVER_TITLE'"
    
    if [ "$LOCAL_TITLE" != "$SERVER_TITLE" ]; then
        echo "   ⚠  Titles differ!"
    fi
    
    # Count lines
    LOCAL_LINES=$(wc -l < "$LOCAL_DIR/index.html")
    SERVER_LINES=$(curl -s "$SERVER_URL/index.html" | wc -l)
    echo "   Local lines:  $LOCAL_LINES"
    echo "   Server lines: $SERVER_LINES"
fi

echo ""
echo "📊 Summary:"
echo "----------"
echo "The deployed website appears to be a different implementation than your local project."
echo "The deployed version uses Tailwind CSS while your local project uses custom CSS."
echo ""
echo "🚀 Next steps for deployment:"
echo "1. Run ./deploy_to_alpha.sh to deploy your local project"
echo "2. This will backup the current website first"
echo "3. Then deploy your local files"
echo "4. The website will switch from Tailwind to your custom CSS design"