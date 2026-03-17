# 🚀 Happy Hours Website Deployment Package

## 📋 Overview
This package contains the complete Happy Hours website ready for deployment to `alpha.lovehappyhours.com`.

## 📁 Package Contents
- `website_files/` - Complete website files
- `deploy_instructions.sh` - Deployment instructions
- `backup/` - Backup of current website

## 🎯 Target Server
- **Domain:** alpha.lovehappyhours.com
- **IP:** 87.106.214.100
- **Web Root:** `/var/www/html/` (nginx)
- **Python Server:** Port 5050

## 🔧 Current Status (Before Deployment)
The current website at `https://alpha.lovehappyhours.com`:
- Uses Tailwind CSS framework
- Shows "HappyHours.ai" title
- Has interactive maps with Leaflet.js
- Lists businesses in Bangkok

## 🆕 New Version (This Deployment)
Your local project features:
- Custom CSS design (not Tailwind)
- Complete Happy Hours website
- Bangkok and Mumbai cities
- Interactive business listings
- Search functionality
- Responsive design

## 🚀 Deployment Methods

### Method 1: Manual SSH Deployment
```bash
# 1. Backup current website
sudo cp -r /var/www/html /var/www/html.backup.$(date +%Y%m%d)

# 2. Copy new files
sudo cp -r website_files/* /var/www/html/

# 3. Set permissions
sudo chown -R www-data:www-data /var/www/html/
sudo chmod -R 755 /var/www/html/

# 4. Restart nginx
sudo systemctl restart nginx

# 5. Start Python server (port 5050)
cd /var/www/html
nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &
```

### Method 2: Using SCP
```bash
# Copy files to server
scp -r website_files/* root@alpha.lovehappyhours.com:/var/www/html/

# Restart services
ssh root@alpha.lovehappyhours.com "systemctl restart nginx"
```

### Method 3: Web-based Upload
If SSH is not available, you can:
1. Zip the website_files directory
2. Upload via FTP/SFTP client
3. Extract to `/var/www/html/`
4. Restart nginx

## 📊 Verification Steps
After deployment, verify:
1. `https://alpha.lovehappyhours.com` loads without errors
2. All JavaScript files are accessible
3. Maps load correctly
4. Business data displays properly
5. Search functionality works

## 🔄 Rollback Instructions
If something goes wrong:
```bash
# Restore from backup
sudo rm -rf /var/www/html/*
sudo cp -r /var/www/html.backup.*/* /var/www/html/
sudo systemctl restart nginx
```

## 📞 Support
If deployment fails:
1. Check nginx error logs: `sudo tail -f /var/log/nginx/error.log`
2. Check Python server logs: `tail -f /var/log/happyhours_python.log`
3. Verify file permissions
4. Check firewall settings (ports 80, 443, 5050)

## ✅ Success Criteria
- Website loads at `https://alpha.lovehappyhours.com`
- All features work correctly
- No JavaScript errors in browser console
- Mobile responsive design works
- Search and filter functionality works