#!/bin/bash

# GitHub Sync Script for OpenClaw Memory
# This script commits and pushes memory files to GitHub

set -e

WORKSPACE_DIR="/root/.openclaw/workspace-bot1"
LOG_FILE="$WORKSPACE_DIR/github_sync.log"
REPO_NAME="ionosopenclaw"

cd "$WORKSPACE_DIR"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "Starting GitHub sync for $REPO_NAME"

# Check if Git is configured
if [ ! -d ".git" ]; then
    log "ERROR: Not a Git repository. Run setup_github.sh first."
    exit 1
fi

# Check if remote is configured
if ! git remote | grep -q origin; then
    log "ERROR: No remote 'origin' configured. Run setup_github.sh first."
    exit 1
fi

# Check for any changes
if git status --porcelain | grep -q "."; then
    log "Changes detected in workspace"
    
    # Add all files (or just memory/ if you prefer)
    git add .
    
    # Create commit
    COMMIT_MSG="OpenClaw memory update: $(date '+%Y-%m-%d %H:%M:%S UTC')"
    git commit -m "$COMMIT_MSG" || {
        log "No changes to commit (might be empty commit)"
        exit 0
    }
    
    log "Committed changes: $COMMIT_MSG"
    
    # Push to GitHub
    if git push origin main 2>&1 | tee -a "$LOG_FILE"; then
        log "Successfully pushed to GitHub repository: $REPO_NAME"
    elif git push origin master 2>&1 | tee -a "$LOG_FILE"; then
        log "Successfully pushed to GitHub repository: $REPO_NAME (master branch)"
    else
        log "ERROR: Failed to push to GitHub"
        log "Check your Git configuration and network connection"
        exit 1
    fi
else
    log "No changes detected in workspace"
fi

log "GitHub sync completed"