#!/bin/bash

# ================================================
# 🚀 DEPLOY TO MAIN WEBSITE (HTTPS)
# ================================================
# This script helps deploy your local project to the main website
# at https://alpha.lovehappyhours.com
# ================================================

echo "🚀 Main Website Deployment Assistant"
echo "==================================="
echo ""
echo "Current status:"
echo "• Python server (port 5050): ✅ Your local project is deployed"
echo "• Main website (HTTPS):       ⚠  Still shows Tailwind version"
echo ""
echo "To deploy your project to the main website, follow these steps:"
echo ""

# Step 1: Check current website
echo "1. 📋 Check current main website:"
curl -s https://alpha.lovehappyhours.com | grep -o "<title>[^<]*</title>" | sed 's/^/   Title: /'
echo ""

# Step 2: Show what should be deployed
echo "2. 📁 Your local project files:"
ls -la /root/.openclaw/workspace-bot1/happy-hours-project/*.{html,js,json,py} 2>/dev/null | awk '{print "   "$9" ("$5" bytes)"}'
echo ""

# Step 3: Deployment options
echo "3. 🚀 Deployment Options:"
echo ""
echo "   Option A: Manual SSH Deployment"
echo "   ---------------------------------"
echo "   1. SSH to the server:"
echo "      ssh root@alpha.lovehappyhours.com"
echo ""
echo "   2. Backup current website:"
echo "      sudo cp -r /var/www/html /var/www/html.backup.\$(date +%Y%m%d)"
echo ""
echo "   3. Copy your files:"
echo "      cd /root/.openclaw/workspace-bot1/happy-hours-project"
echo "      sudo cp -r * /var/www/html/"
echo ""
echo "   4. Restart nginx:"
echo "      sudo systemctl restart nginx"
echo ""
echo "   Option B: Using SCP (if SSH keys are set up)"
echo "   --------------------------------------------"
echo "   1. Copy all files:"
echo "      cd /root/.openclaw/workspace-bot1/happy-hours-project"
echo "      scp -r * root@alpha.lovehappyhours.com:/var/www/html/"
echo ""
echo "   2. Restart nginx:"
echo "      ssh root@alpha.lovehappyhours.com 'systemctl restart nginx'"
echo ""
echo "   Option C: Web-based deployment"
echo "   ------------------------------"
echo "   1. The deployment package is ready:"
echo "      Location: /root/.openclaw/workspace-bot1/deploy_package.zip"
echo "      Size: $(du -h /root/.openclaw/workspace-bot1/deploy_package.zip | cut -f1)"
echo ""
echo "   2. Upload this zip file to the server via:"
echo "      • FTP/SFTP client"
echo "      • Web file manager"
echo "      • SSH file transfer"
echo ""
echo "   3. On the server, extract and run:"
echo "      unzip deploy_package.zip"
echo "      cd deploy_package"
echo "      sudo ./deploy.sh"
echo ""

# Step 4: Verification
echo "4. ✅ Verification steps after deployment:"
echo ""
echo "   Check main website:"
echo "   curl -s https://alpha.lovehappyhours.com | grep -o '<title>[^<]*</title>'"
echo ""
echo "   Should show: '<title>Happy Hours</title>'"
echo ""
echo "   Check that all features work:"
echo "   • Maps load correctly"
echo "   • Business data displays"
echo "   • Search works"
echo "   • Mobile responsive"
echo ""

# Step 5: Quick test
echo "5. 🔍 Quick test - Python server vs Main website:"
echo ""
echo "   Python server (port 5050):"
PYTHON_TITLE=$(curl -s http://alpha.lovehappyhours.com:5050 | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//')
echo "   • http://alpha.lovehappyhours.com:5050"
echo "   • Title: '$PYTHON_TITLE'"
echo ""
echo "   Main website (HTTPS):"
MAIN_TITLE=$(curl -s https://alpha.lovehappyhours.com | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//')
echo "   • https://alpha.lovehappyhours.com"
echo "   • Title: '$MAIN_TITLE'"
echo ""
echo "   Goal: Both should show 'Happy Hours'"
echo ""

echo "📋 Summary:"
echo "----------"
echo "Your local project is successfully deployed to port 5050."
echo "To make it the main website (HTTPS), you need to:"
echo "1. Access the server at alpha.lovehappyhours.com"
echo "2. Replace files in /var/www/html/"
echo "3. Restart nginx"
echo ""
echo "The deployment package is ready at:"
echo "/root/.openclaw/workspace-bot1/deploy_package.zip"
echo ""
echo "Would you like me to:"
echo "1. Try Option B (SCP) if we set up SSH keys?"
echo "2. Provide more detailed instructions for a specific method?"
echo "3. Help troubleshoot if deployment fails?"