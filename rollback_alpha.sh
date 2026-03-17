#!/bin/bash

# ================================================
# 🔄 ROLLBACK ALPHA DEPLOYMENT
# ================================================
# Use this to rollback to a previous backup
# ================================================

SERVER_IP="alpha.lovehappyhours.com"
SERVER_USER="root"
WEB_ROOT="/var/www/html"
BACKUP_DIR="/var/www/backups"

echo "Available backups on server:"
ssh ${SERVER_USER}@${SERVER_IP} "ls -lt ${BACKUP_DIR}/website_backup_*.tar.gz 2>/dev/null" || echo "No backups found"

echo ""
read -p "Enter backup filename to restore (or press Enter for latest): " BACKUP_FILE

if [ -z "$BACKUP_FILE" ]; then
    BACKUP_FILE=$(ssh ${SERVER_USER}@${SERVER_IP} "ls -t ${BACKUP_DIR}/website_backup_*.tar.gz 2>/dev/null | head -1")
fi

if [ -z "$BACKUP_FILE" ]; then
    echo "❌ No backup found to restore"
    exit 1
fi

echo ""
echo "Restoring from: $BACKUP_FILE"
echo "This will overwrite current website at ${WEB_ROOT}"
read -p "Are you sure? (y/N): " CONFIRM

if [[ ! $CONFIRM =~ ^[Yy]$ ]]; then
    echo "Rollback cancelled"
    exit 0
fi

# Restore backup
ssh ${SERVER_USER}@${SERVER_IP} << RESTORE_EOF
    echo "Stopping services..."
    systemctl stop nginx
    pkill -f "python.*serve.py" 2>/dev/null || true
    
    echo "Restoring backup..."
    rm -rf ${WEB_ROOT}/*
    tar -xzf "${BACKUP_FILE}" -C ${WEB_ROOT}/
    
    echo "Starting services..."
    systemctl start nginx
    cd ${WEB_ROOT}
    nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
    
    echo "✅ Rollback complete from ${BACKUP_FILE}"
RESTORE_EOF

echo ""
echo "✅ Rollback completed successfully"
echo "Website should now be restored from backup"
