# 🔑 SSH Deployment Guide for alpha.lovehappyhours.com

## 📋 Quick Start

### 1. SSH to the Server
```bash
ssh root@alpha.lovehappyhours.com
```

### 2. Run the Deployment Script
Once logged in, run:
```bash
# Download and run the deployment script
curl -s https://raw.githubusercontent.com/yourusername/deploy/main/remote_deploy.sh | bash
```

**OR** if you have the script locally:
```bash
# Copy the script to the server first
scp /root/.openclaw/workspace-bot1/remote_deploy.sh root@alpha.lovehappyhours.com:/tmp/

# Then SSH and run it
ssh root@alpha.lovehappyhours.com "chmod +x /tmp/remote_deploy.sh && /tmp/remote_deploy.sh"
```

## 🔧 Manual Deployment Steps

If you prefer manual control, here are the exact commands:

### Step 1: SSH to Server
```bash
ssh root@alpha.lovehappyhours.com
```

### Step 2: Backup Current Website
```bash
# Create backup directory
mkdir -p /var/www/backups

# Create timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Backup current website
tar -czf "/var/www/backups/website_backup_$TIMESTAMP.tar.gz" -C /var/www/html .
echo "✅ Backup created: /var/www/backups/website_backup_$TIMESTAMP.tar.gz"
```

### Step 3: Prepare Your Files
You have several options:

**Option A: Copy from local machine**
```bash
# From YOUR LOCAL machine (not the server):
scp -r /root/.openclaw/workspace-bot1/happy-hours-project/* root@alpha.lovehappyhours.com:/tmp/happy-hours/
```

**Option B: Clone from GitHub** (if you have a repo)
```bash
# On the SERVER:
git clone https://github.com/yourusername/happy-hours.git /tmp/happy-hours
```

**Option C: Upload via SCP/FTP**
Upload your files to `/tmp/happy-hours/` on the server.

### Step 4: Deploy Files
```bash
# On the SERVER:
# Clean web root
rm -rf /var/www/html/*

# Copy new files
cp -r /tmp/happy-hours/* /var/www/html/

# Set permissions
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html
```

### Step 5: Restart Services
```bash
# Restart nginx
systemctl restart nginx

# Start Python server (if needed)
cd /var/www/html
pkill -f "python.*serve.py" 2>/dev/null || true
nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
```

### Step 6: Verify
```bash
# Check nginx
systemctl status nginx

# Test website
curl -s http://localhost/ | grep -o "<title>[^<]*</title>"

# Should show: <title>Happy Hours</title>
```

## 🚀 One-Liner Deployment

If you want to deploy everything in one command (from your local machine):

```bash
# 1. Copy files to server
scp -r /root/.openclaw/workspace-bot1/happy-hours-project/* root@alpha.lovehappyhours.com:/tmp/happy-hours-deploy/

# 2. Run deployment commands remotely
ssh root@alpha.lovehappyhours.com "
    # Backup
    mkdir -p /var/www/backups
    tar -czf \"/var/www/backups/website_backup_\$(date +%Y%m%d_%H%M%S).tar.gz\" -C /var/www/html .
    
    # Deploy
    rm -rf /var/www/html/*
    cp -r /tmp/happy-hours-deploy/* /var/www/html/
    chown -R www-data:www-data /var/www/html
    chmod -R 755 /var/www/html
    
    # Restart
    systemctl restart nginx
    cd /var/www/html
    pkill -f \"python.*serve.py\" 2>/dev/null || true
    nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
    
    echo '✅ Deployment complete!'
    echo '🌐 Website: https://alpha.lovehappyhours.com'
"
```

## 🛠️ Troubleshooting

### If SSH asks for password:
```bash
# Try default/common passwords
# Or check if you have SSH keys set up

# Generate SSH key on your local machine:
ssh-keygen -t rsa -f ~/.ssh/id_rsa_alpha

# Copy to server:
ssh-copy-id -i ~/.ssh/id_rsa_alpha.pub root@alpha.lovehappyhours.com
```

### If nginx fails to restart:
```bash
# Check nginx configuration
nginx -t

# Check error logs
tail -f /var/log/nginx/error.log
```

### If website doesn't load:
```bash
# Check if nginx is running
systemctl status nginx

# Check firewall
ufw status

# Check port 80/443
netstat -tulpn | grep :80
netstat -tulpn | grep :443
```

## 🔄 Rollback

If something goes wrong:
```bash
# Find latest backup
LATEST_BACKUP=$(ls -t /var/www/backups/website_backup_*.tar.gz | head -1)

# Restore
rm -rf /var/www/html/*
tar -xzf "$LATEST_BACKUP" -C /var/www/html/
systemctl restart nginx

echo "✅ Rollback complete from: $LATEST_BACKUP"
```

## 📞 Support

Need help?
1. Check logs: `/var/log/nginx/error.log`
2. Test connectivity: `curl -v http://localhost/`
3. Verify files: `ls -la /var/www/html/`

## ✅ Success Checklist

- [ ] SSH access works
- [ ] Backup created successfully
- [ ] Files copied to `/var/www/html/`
- [ ] nginx restarted without errors
- [ ] Website loads at `https://alpha.lovehappyhours.com`
- [ ] All features work correctly
- [ ] Mobile responsive design works