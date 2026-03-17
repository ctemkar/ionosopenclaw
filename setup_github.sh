#!/bin/bash

# Setup script for GitHub repository: ionosopenclaw
# This script helps configure Git and push to GitHub

echo "================================================"
echo "GitHub Repository Setup: ionosopenclaw"
echo "================================================"

# Check if Git is installed
if ! command -v git &> /dev/null; then
    echo "ERROR: Git is not installed. Please install Git first."
    exit 1
fi

# Check if we're in the workspace directory
if [ ! -d "/root/.openclaw/workspace-bot1" ]; then
    echo "ERROR: This script must be run from the workspace directory"
    exit 1
fi

cd /root/.openclaw/workspace-bot1

# Check if Git is initialized
if [ ! -d ".git" ]; then
    echo "Initializing Git repository..."
    git init
fi

# Configure Git user (update these with your information)
echo ""
echo "Configuring Git user..."
echo "Please update the following information with your GitHub details:"
echo ""
read -p "Enter your GitHub username: " github_username
read -p "Enter your GitHub email: " github_email

git config user.name "$github_username"
git config user.email "$github_email"

echo ""
echo "Git configuration:"
echo "  User: $(git config user.name)"
echo "  Email: $(git config user.email)"

# Check for existing remote
if git remote | grep -q origin; then
    echo ""
    echo "Remote 'origin' already exists:"
    git remote -v
    echo ""
    read -p "Do you want to change the remote URL? (y/n): " change_remote
    if [ "$change_remote" = "y" ]; then
        git remote remove origin
    else
        echo "Keeping existing remote."
        exit 0
    fi
fi

# Set up remote repository
echo ""
echo "Setting up GitHub remote repository..."
echo "You need to create a repository called 'ionosopenclaw' on GitHub first."
echo ""
echo "Go to: https://github.com/new"
echo "Repository name: ionosopenclaw"
echo "Description: OpenClaw workspace and memory"
echo "Visibility: Public or Private (your choice)"
echo ""
echo "After creating the repository, you'll get a URL like:"
echo "  https://github.com/YOUR_USERNAME/ionosopenclaw.git"
echo ""
read -p "Enter the GitHub repository URL: " github_url

if [ -z "$github_url" ]; then
    echo "ERROR: No URL provided. Exiting."
    exit 1
fi

# Add remote
git remote add origin "$github_url"

echo ""
echo "Remote configured:"
git remote -v

# Create initial commit
echo ""
echo "Creating initial commit..."
git add .

# Check if there are changes to commit
if git diff --cached --quiet && git diff --quiet; then
    echo "No changes to commit."
else
    git commit -m "Initial commit: OpenClaw workspace with memory files"
    echo "Initial commit created."
fi

# Push to GitHub
echo ""
echo "Pushing to GitHub..."
echo "You may be prompted for your GitHub credentials."
echo ""
echo "Options for authentication:"
echo "1. Personal Access Token (recommended)"
echo "2. SSH key"
echo "3. GitHub CLI"
echo ""
echo "If using HTTPS with token, update the remote URL:"
echo "  git remote set-url origin https://USERNAME:TOKEN@github.com/USERNAME/ionosopenclaw.git"
echo ""
read -p "Ready to push? (y/n): " ready_to_push

if [ "$ready_to_push" = "y" ]; then
    git push -u origin main || git push -u origin master
    echo ""
    echo "Push completed!"
else
    echo ""
    echo "You can push manually later with:"
    echo "  git push -u origin main"
    echo "or"
    echo "  git push -u origin master"
fi

# Create automation script for regular commits
echo ""
echo "Creating automation script for regular memory commits..."
cat > /root/.openclaw/workspace-bot1/commit_memory.sh << 'EOF'
#!/bin/bash

# Script to automatically commit and push memory changes
# Run this regularly (e.g., via cron) to backup memory to GitHub

cd /root/.openclaw/workspace-bot1

# Check for changes in memory files
if git diff --name-only | grep -q "memory/" || git diff --cached --name-only | grep -q "memory/"; then
    echo "[$(date)] Changes detected in memory files"
    
    # Add memory files
    git add memory/
    
    # Commit with timestamp
    git commit -m "Memory update: $(date '+%Y-%m-%d %H:%M:%S')"
    
    # Push to GitHub
    if git push origin main 2>/dev/null || git push origin master 2>/dev/null; then
        echo "[$(date)] Successfully pushed memory updates to GitHub"
    else
        echo "[$(date)] Failed to push to GitHub"
    fi
else
    echo "[$(date)] No changes in memory files"
fi
EOF

chmod +x /root/.openclaw/workspace-bot1/commit_memory.sh

echo ""
echo "Automation script created: commit_memory.sh"
echo "You can run it manually or set up a cron job:"
echo ""
echo "To run every hour:"
echo "  0 * * * * /root/.openclaw/workspace-bot1/commit_memory.sh >> /root/.openclaw/workspace-bot1/github_sync.log 2>&1"
echo ""
echo "To run every day at midnight:"
echo "  0 0 * * * /root/.openclaw/workspace-bot1/commit_memory.sh >> /root/.openclaw/workspace-bot1/github_sync.log 2>&1"

echo ""
echo "================================================"
echo "Setup complete!"
echo "================================================"
echo ""
echo "Next steps:"
echo "1. Run ./commit_memory.sh to test the automation"
echo "2. Set up a cron job for automatic backups"
echo "3. Check your GitHub repository: $github_url"
echo ""
echo "Your memory files will now be backed up to GitHub regularly."