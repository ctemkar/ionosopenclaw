#!/bin/bash

echo "🔑 Setting up SSH keys for passwordless deployment"
echo ""

SERVER="alpha.lovehappyhours.com"
USER="root"
KEY_FILE="$HOME/.ssh/id_rsa_alpha"

# Step 1: Generate SSH key (if not exists)
echo "1. Generating SSH key..."
if [ ! -f "$KEY_FILE" ]; then
    ssh-keygen -t rsa -b 4096 -f "$KEY_FILE" -N "" -q
    echo "✅ New SSH key generated: $KEY_FILE"
else
    echo "✅ SSH key already exists: $KEY_FILE"
fi

# Step 2: Copy public key to server
echo ""
echo "2. Copying public key to server..."
echo "   You'll need to enter the password ONE LAST TIME for this step."

# Try to copy the key
ssh-copy-id -i "$KEY_FILE.pub" "$USER@$SERVER" 2>/dev/null

if [ $? -eq 0 ]; then
    echo "✅ Public key copied successfully!"
else
    echo ""
    echo "⚠️  Manual setup required. Run these commands:"
    echo ""
    echo "   # Copy your public key:"
    echo "   cat $KEY_FILE.pub | ssh $USER@$SERVER 'mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys'"
    echo ""
    echo "   # Set correct permissions:"
    echo "   ssh $USER@$SERVER 'chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys'"
    exit 1
fi

# Step 3: Test passwordless login
echo ""
echo "3. Testing passwordless login..."
ssh -i "$KEY_FILE" "$USER@$SERVER" "echo '✅ SSH keys working! Passwordless login successful.'"

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 SUCCESS! You can now deploy without passwords!"
    echo ""
    echo "Update your deployment script to use the key:"
    echo "  ssh -i $KEY_FILE $USER@$SERVER"
    echo ""
    echo "Or update ~/.ssh/config with:"
    echo "  Host alpha"
    echo "    HostName alpha.lovehappyhours.com"
    echo "    User root"
    echo "    IdentityFile $KEY_FILE"
else
    echo "❌ Passwordless login test failed"
    exit 1
fi

# Step 4: Create SSH config for easy access
echo ""
echo "4. Creating SSH config..."
mkdir -p ~/.ssh
cat >> ~/.ssh/config << EOF

# Alpha server - passwordless deployment
Host alpha
    HostName alpha.lovehappyhours.com
    User root
    IdentityFile $KEY_FILE
    IdentitiesOnly yes
EOF

chmod 600 ~/.ssh/config

echo "✅ SSH config created!"
echo ""
echo "Now you can use:"
echo "  ssh alpha  # Instead of ssh root@alpha.lovehappyhours.com"
echo ""
echo "And deployment will be passwordless! 🚀"