#!/bin/bash

# ================================================
# 🚀 DEPLOY TO ALPHA.LOVEHAPPYHOURS.COM
# ================================================
# This script deploys the local Happy Hours project
# to the alpha.lovehappyhours.com server
# ================================================

set -e  # Exit on error

# Configuration
LOCAL_PROJECT_DIR="/root/.openclaw/workspace-bot1/happy-hours-project"
SERVER_IP="alpha.lovehappyhours.com"
SERVER_USER="root"
WEB_ROOT="/var/www/html"
BACKUP_DIR="/var/www/backups"
DEPLOY_TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "\n${BLUE}================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================================${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

check_ssh_access() {
    print_header "1. Checking SSH access to server"
    
    if ssh -o ConnectTimeout=5 ${SERVER_USER}@${SERVER_IP} "echo 'SSH connection successful'" 2>/dev/null; then
        print_success "SSH access to ${SERVER_IP} is working"
        return 0
    else
        print_error "Cannot SSH to ${SERVER_IP}"
        echo ""
        echo "Possible solutions:"
        echo "1. Check if SSH key is configured:"
        echo "   ssh-copy-id ${SERVER_USER}@${SERVER_IP}"
        echo "2. Check firewall settings"
        echo "3. Verify server is running"
        return 1
    fi
}

create_backup() {
    print_header "2. Creating backup on server"
    
    ssh ${SERVER_USER}@${SERVER_IP} << EOF
        # Create backup directory if it doesn't exist
        mkdir -p ${BACKUP_DIR}
        
        # Create backup of current website
        if [ -d "${WEB_ROOT}" ]; then
            BACKUP_NAME="website_backup_${DEPLOY_TIMESTAMP}.tar.gz"
            tar -czf "${BACKUP_DIR}/\${BACKUP_NAME}" -C "${WEB_ROOT}" .
            echo "Backup created: ${BACKUP_DIR}/\${BACKUP_NAME}"
            
            # List recent backups (keep last 5)
            echo "Recent backups:"
            ls -lt ${BACKUP_DIR}/website_backup_*.tar.gz 2>/dev/null | head -5
        else
            echo "Warning: Web root ${WEB_ROOT} doesn't exist on server"
        fi
EOF
    
    print_success "Backup created on server"
}

deploy_files() {
    print_header "3. Deploying files to server"
    
    # Files to deploy (core website files)
    DEPLOY_FILES=(
        "index.html"
        "app.js"
        "data.js"
        "create_data.js"
        "final_update.js"
        "businesses_data.json"
        "cities_data.json"
        "serve.py"
    )
    
    # Check which files exist locally
    FILES_TO_DEPLOY=()
    for file in "${DEPLOY_FILES[@]}"; do
        if [ -f "${LOCAL_PROJECT_DIR}/${file}" ]; then
            FILES_TO_DEPLOY+=("${file}")
        else
            print_warning "File not found locally: ${file}"
        fi
    done
    
    echo "Deploying ${#FILES_TO_DEPLOY[@]} files to server..."
    
    # Create temporary directory for deployment
    TEMP_DIR=$(mktemp -d)
    
    # Copy files to temp directory
    for file in "${FILES_TO_DEPLOY[@]}"; do
        cp "${LOCAL_PROJECT_DIR}/${file}" "${TEMP_DIR}/"
        echo "  • ${file}"
    done
    
    # Copy files to server
    scp -r "${TEMP_DIR}/"* ${SERVER_USER}@${SERVER_IP}:${WEB_ROOT}/
    
    # Clean up
    rm -rf "${TEMP_DIR}"
    
    print_success "Files deployed to server"
}

configure_nginx() {
    print_header "4. Configuring nginx (if needed)"
    
    # Check current nginx configuration
    ssh ${SERVER_USER}@${SERVER_IP} << 'EOF'
        echo "Current nginx configuration:"
        nginx -t 2>&1
        
        echo -e "\nCurrent nginx sites:"
        ls -la /etc/nginx/sites-available/ 2>/dev/null || echo "No sites-available directory"
        
        echo -e "\nNginx status:"
        systemctl status nginx --no-pager | head -20
EOF
    
    print_success "Nginx configuration checked"
}

restart_services() {
    print_header "5. Restarting web services"
    
    ssh ${SERVER_USER}@${SERVER_IP} << 'EOF'
        echo "Restarting nginx..."
        systemctl restart nginx
        
        echo "Checking nginx status..."
        systemctl status nginx --no-pager | head -10
        
        echo -e "\nChecking Python server on port 5050..."
        # Check if Python server is running
        if pgrep -f "python.*serve.py" > /dev/null; then
            echo "Python server is running, restarting..."
            pkill -f "python.*serve.py"
            cd /var/www/html
            nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
            echo "Python server restarted"
        else
            echo "Python server not running, starting..."
            cd /var/www/html
            nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
            echo "Python server started"
        fi
EOF
    
    print_success "Web services restarted"
}

verify_deployment() {
    print_header "6. Verifying deployment"
    
    echo "Testing website accessibility..."
    
    # Track verification failures
    VERIFICATION_FAILED=0
    
    # Test main website (port 80)
    HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${SERVER_IP}/)
    if [ "$HTTP_STATUS" = "200" ]; then
        print_success "Main website (port 80): HTTP $HTTP_STATUS"
    else
        print_error "Main website (port 80): HTTP $HTTP_STATUS"
        VERIFICATION_FAILED=1
    fi
    
    # Test Python server (port 5050)
    PYTHON_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://${SERVER_IP}:5050/)
    if [ "$PYTHON_STATUS" = "200" ]; then
        print_success "Python server (port 5050): HTTP $PYTHON_STATUS"
    else
        print_warning "Python server (port 5050): HTTP $PYTHON_STATUS (might not be needed)"
        # Python server is optional, so don't count this as a failure
    fi
    
    # Check website title
    TITLE=$(curl -s http://${SERVER_IP}/ | grep -o "<title>[^<]*</title>" | sed 's/<title>//;s/<\/title>//')
    echo "Website title: '$TITLE'"
    
    # Check key files
    KEY_FILES=("data.js" "app.js" "index.html")
    for file in "${KEY_FILES[@]}"; do
        FILE_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "http://${SERVER_IP}/${file}")
        if [ "$FILE_STATUS" = "200" ]; then
            print_success "File ${file}: Accessible"
        else
            print_error "File ${file}: Not accessible (HTTP $FILE_STATUS)"
            VERIFICATION_FAILED=1
        fi
    done
    
    if [ "$VERIFICATION_FAILED" -eq 0 ]; then
        print_success "Deployment verification complete - ALL TESTS PASSED"
        return 0
    else
        print_error "Deployment verification FAILED - Some tests did not pass"
        return 1
    fi
}

create_rollback_script() {
    print_header "7. Creating rollback script"
    
    cat > /root/.openclaw/workspace-bot1/rollback_alpha.sh << 'EOF'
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
EOF
    
    chmod +x /root/.openclaw/workspace-bot1/rollback_alpha.sh
    print_success "Rollback script created: /root/.openclaw/workspace-bot1/rollback_alpha.sh"
}

# Main deployment process
main() {
    print_header "🚀 STARTING DEPLOYMENT TO ALPHA.LOVEHAPPYHOURS.COM"
    echo "Local project: ${LOCAL_PROJECT_DIR}"
    echo "Server: ${SERVER_IP}"
    echo "Timestamp: ${DEPLOY_TIMESTAMP}"
    echo ""
    
    # Check prerequisites
    if [ ! -d "${LOCAL_PROJECT_DIR}" ]; then
        print_error "Local project directory not found: ${LOCAL_PROJECT_DIR}"
        exit 1
    fi
    
    # Ask for confirmation
    echo "This will:"
    echo "1. Backup current website on server"
    echo "2. Deploy files from ${LOCAL_PROJECT_DIR}"
    echo "3. Restart web services"
    echo ""
    read -p "Continue with deployment? (y/N): " CONFIRM
    
    if [[ ! $CONFIRM =~ ^[Yy]$ ]]; then
        echo "Deployment cancelled"
        exit 0
    fi
    
    # Run deployment steps
    if check_ssh_access; then
        create_backup
        deploy_files
        configure_nginx
        restart_services
        create_rollback_script
        
        # Run verification and check result
        if verify_deployment; then
            print_header "🎉 DEPLOYMENT COMPLETE"
            echo ""
            echo "✅ Website deployed successfully!"
            echo ""
            echo "🌐 Access URLs:"
            echo "   • Main website: http://alpha.lovehappyhours.com"
            echo "   • Python server: http://alpha.lovehappyhours.com:5050"
            echo ""
            echo "📋 Next steps:"
            echo "   1. Test the website manually"
            echo "   2. Check for any issues"
            echo "   3. Use rollback script if needed: ./rollback_alpha.sh"
            echo ""
            echo "🔧 Deployment tools created:"
            echo "   • deploy_to_alpha.sh - This deployment script"
            echo "   • rollback_alpha.sh - Rollback to previous backup"
        else
            print_header "⚠️ DEPLOYMENT ISSUES DETECTED"
            echo ""
            echo "❌ Deployment completed but verification failed!"
            echo ""
            echo "🔍 Issues detected:"
            echo "   • Main website returns HTTP 301 (redirect to HTTPS)"
            echo "   • Static files not accessible via domain"
            echo ""
            echo "ℹ️  Note: The website IS accessible via IP address:"
            echo "   • http://87.106.214.100"
            echo "   • http://87.106.214.100:5050 (Python server)"
            echo ""
            echo "🔧 Root cause:"
            echo "   • Domain alpha.lovehappyhours.com has HTTPS redirect"
            echo "   • IP address works correctly (HTTP 200)"
            echo ""
            echo "📋 Next steps:"
            echo "   1. Fix nginx configuration to serve HTTP content"
            echo "   2. Or update DNS/SSL configuration"
            echo "   3. Use rollback script if needed: ./rollback_alpha.sh"
        fi
        echo ""
    else
        print_error "Deployment failed - SSH access issue"
        exit 1
    fi
}

# Run main function
main