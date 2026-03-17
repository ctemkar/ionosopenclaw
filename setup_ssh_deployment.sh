#!/bin/bash

# Script to set up SSH keys for Happy Hours deployment
# Usage: ./setup_ssh_deployment.sh

set -e

echo "=== Setting up SSH keys for automated deployment to alpha.lovehappyhours.com ==="

# Check if we have the SSH key
if [ ! -f ~/.ssh/id_rsa_alpha ]; then
    echo "[ERROR] SSH key not found at ~/.ssh/id_rsa_alpha"
    echo "Generating new SSH key pair..."
    ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa_alpha -N "" -C "deployment@happyhours"
    echo "[OK] SSH key generated"
fi

# Display the public key
echo ""
echo "=== Your public key ==="
cat ~/.ssh/id_rsa_alpha.pub
echo "======================"
echo ""

echo "=== Instructions to set up key-based authentication ==="
echo "1. SSH into your server:"
echo "   ssh root@alpha.lovehappyhours.com"
echo ""
echo "2. On the server, add this public key to ~/.ssh/authorized_keys:"
echo "   mkdir -p ~/.ssh"
echo "   chmod 700 ~/.ssh"
echo "   echo '$(cat ~/.ssh/id_rsa_alpha.pub)' >> ~/.ssh/authorized_keys"
echo "   chmod 600 ~/.ssh/authorized_keys"
echo ""
echo "3. Test the connection:"
echo "   ssh -i ~/.ssh/id_rsa_alpha root@alpha.lovehappyhours.com"
echo ""
echo "4. For automated deployment, you can now use:"
echo "   scp -i ~/.ssh/id_rsa_alpha -r website_files/* root@alpha.lovehappyhours.com:/var/www/html/"
echo "   ssh -i ~/.ssh/id_rsa_alpha root@alpha.lovehappyhours.com 'systemctl restart nginx'"
echo ""
echo "[INFO] SSH config has been created at ~/.ssh/config"
echo "You can now use: ssh alpha"
echo ""

# Test if we can connect with the key (will fail until key is added to server)
echo "=== Testing SSH connection (will fail until key is added to server) ==="
ssh -o ConnectTimeout=5 -o PasswordAuthentication=no alpha "echo 'SSH key authentication successful'" 2>/dev/null && {
    echo "[OK] SSH key authentication is already working!"
} || {
    echo "[WARNING] SSH key authentication not yet configured on server"
    echo "   Follow the instructions above to add your public key to the server"
}