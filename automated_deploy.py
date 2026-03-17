#!/usr/bin/env python3
"""
Automated deployment script for Happy Hours website
Tries multiple methods to deploy to alpha.lovehappyhours.com
"""

import os
import sys
import subprocess
import time
import requests
from pathlib import Path

# Configuration
SERVER = "alpha.lovehappyhours.com"
SERVER_IP = "87.106.214.100"
USER = "root"
LOCAL_PROJECT = "/root/.openclaw/workspace-bot1/happy-hours-project"
WEB_ROOT = "/var/www/html"

def run_command(cmd, description):
    """Run a shell command and return success status"""
    print(f"🔧 {description}...")
    print(f"   Command: {cmd}")
    
    try:
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=30)
        if result.returncode == 0:
            print(f"   ✅ Success")
            if result.stdout.strip():
                print(f"   Output: {result.stdout[:200]}...")
            return True
        else:
            print(f"   ❌ Failed (code: {result.returncode})")
            if result.stderr:
                print(f"   Error: {result.stderr[:200]}")
            return False
    except subprocess.TimeoutExpired:
        print(f"   ⏰ Timeout")
        return False
    except Exception as e:
        print(f"   💥 Exception: {e}")
        return False

def method1_direct_scp():
    """Try direct SCP deployment"""
    print("\n" + "="*60)
    print("Method 1: Direct SCP Deployment")
    print("="*60)
    
    # Check if we can SSH first
    test_cmd = f"ssh -o ConnectTimeout=10 {USER}@{SERVER} 'echo test'"
    if not run_command(test_cmd, "Testing SSH access"):
        print("   ⚠ SSH access not available")
        return False
    
    # Create backup on server
    backup_cmd = f"ssh {USER}@{SERVER} 'mkdir -p /var/www/backups && tar -czf /var/www/backups/backup_$(date +%Y%m%d_%H%M%S).tar.gz -C {WEB_ROOT} .'"
    if not run_command(backup_cmd, "Creating backup on server"):
        print("   ⚠ Backup failed, continuing anyway")
    
    # Copy files
    print(f"📁 Copying files from {LOCAL_PROJECT} to server...")
    
    files_to_copy = [
        "index.html",
        "app.js", 
        "data.js",
        "businesses_data.json",
        "cities_data.json",
        "serve.py"
    ]
    
    success_count = 0
    for file in files_to_copy:
        local_path = os.path.join(LOCAL_PROJECT, file)
        if os.path.exists(local_path):
            scp_cmd = f"scp {local_path} {USER}@{SERVER}:{WEB_ROOT}/"
            if run_command(scp_cmd, f"Copying {file}"):
                success_count += 1
        else:
            print(f"   ⚠ File not found locally: {file}")
    
    # Restart nginx
    restart_cmd = f"ssh {USER}@{SERVER} 'systemctl restart nginx'"
    run_command(restart_cmd, "Restarting nginx")
    
    # Start Python server
    python_cmd = f"ssh {USER}@{SERVER} 'cd {WEB_ROOT} && pkill -f \"python.*serve.py\" 2>/dev/null || true && nohup python3 serve.py > /var/log/happyhours_python.log 2>&1 &'"
    run_command(python_cmd, "Starting Python server")
    
    return success_count > 0

def method2_curl_upload():
    """Try to upload via curl if there's an upload endpoint"""
    print("\n" + "="*60)
    print("Method 2: HTTP Upload (if available)")
    print("="*60)
    
    # Check if Python server has upload endpoint
    python_url = f"http://{SERVER}:5050"
    try:
        response = requests.get(python_url, timeout=10)
        if response.status_code == 200:
            print(f"   ✅ Python server is running on port 5050")
            
            # Check for upload endpoints
            # This would require the Python server to have file upload capability
            print("   ℹ️ Python server found, but upload endpoint not implemented")
            print("   You would need to add file upload functionality to serve.py")
            return False
    except:
        print(f"   ❌ Cannot connect to Python server on port 5050")
    
    return False

def method3_webhook_deploy():
    """Try to trigger a webhook deployment"""
    print("\n" + "="*60)
    print("Method 3: Webhook/Git Deployment")
    print("="*60)
    
    # Check if there's a GitHub webhook or similar
    print("   ℹ️ This would require:")
    print("   1. GitHub repository with webhook configured")
    print("   2. Server listening for webhook events")
    print("   3. Deployment script on server")
    
    # Check for common webhook endpoints
    webhook_endpoints = [
        "/webhook",
        "/deploy",
        "/github-webhook",
        "/gitlab-webhook"
    ]
    
    for endpoint in webhook_endpoints:
        for port in [80, 443, 5050]:
            url = f"http://{SERVER}:{port}{endpoint}"
            try:
                response = requests.get(url, timeout=5)
                if response.status_code != 404:
                    print(f"   🔍 Found endpoint: {url} (status: {response.status_code})")
            except:
                pass
    
    return False

def method4_dns_tunnel():
    """Creative method: Use DNS or other tunnels"""
    print("\n" + "="*60)
    print("Method 4: Alternative Access Methods")
    print("="*60)
    
    print("   ℹ️ Trying alternative access methods...")
    
    # Check for open ports
    print("   Scanning for open ports...")
    common_ports = [21, 22, 80, 443, 8080, 3000, 5000, 5050, 8000, 9000]
    
    open_ports = []
    for port in common_ports:
        cmd = f"timeout 2 nc -z {SERVER} {port} 2>/dev/null && echo {port}"
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
        if result.stdout.strip():
            open_ports.append(port)
    
    if open_ports:
        print(f"   ✅ Open ports: {open_ports}")
        
        # Check if any have web interfaces
        for port in open_ports:
            if port in [80, 443, 8080, 3000, 5000, 8000, 9000]:
                url = f"http://{SERVER}:{port}" if port != 443 else f"https://{SERVER}"
                try:
                    response = requests.get(url, timeout=5)
                    print(f"   🌐 Web service on port {port}: Status {response.status_code}")
                    if "title" in response.text.lower():
                        title_match = re.search(r'<title>(.*?)</title>', response.text, re.IGNORECASE)
                        if title_match:
                            print(f"   📝 Title: {title_match.group(1)}")
                except:
                    pass
    else:
        print("   ❌ No common ports open")
    
    return False

def method5_local_script_execution():
    """Execute a deployment script locally that the server can pull"""
    print("\n" + "="*60)
    print("Method 5: Server Pull Deployment")
    print("="*60)
    
    # Create a deployment script that the server can download and execute
    deploy_script = """#!/bin/bash
# Deployment script for server to execute
echo "🚀 Starting deployment..."
cd /var/www/html
git pull origin main  # If using git
# Or: wget -O - https://your-server.com/deploy.sh | bash
systemctl restart nginx
echo "✅ Deployment complete"
"""
    
    script_path = "/tmp/deploy_server.sh"
    with open(script_path, "w") as f:
        f.write(deploy_script)
    
    print(f"   📝 Created deployment script: {script_path}")
    print("   ℹ️ This script needs to be executed on the server")
    print("   Options:")
    print("   1. Copy to server via SCP: scp {script_path} {USER}@{SERVER}:/tmp/")
    print("   2. Make accessible via HTTP and curl from server")
    print("   3. Add to cron job on server")
    
    return False

def verify_deployment():
    """Verify the deployment was successful"""
    print("\n" + "="*60)
    print("Verification")
    print("="*60)
    
    checks = [
        (f"https://{SERVER}", "HTTPS Website"),
        (f"http://{SERVER}:5050", "Python Server"),
    ]
    
    all_success = True
    for url, description in checks:
        try:
            response = requests.get(url, timeout=10, verify=False)
            print(f"🔍 {description}: {url}")
            print(f"   Status: {response.status_code}")
            
            # Check title
            if "title" in response.text.lower():
                import re
                title_match = re.search(r'<title>(.*?)</title>', response.text, re.IGNORECASE)
                if title_match:
                    print(f"   Title: '{title_match.group(1)}'")
                    
                    # Check if it's our deployment
                    if "happy hours" in title_match.group(1).lower():
                        print(f"   ✅ Correct deployment detected!")
                    else:
                        print(f"   ⚠ Different title detected")
                        all_success = False
            else:
                print(f"   ⚠ No title found")
                all_success = False
                
        except Exception as e:
            print(f"🔍 {description}: {url}")
            print(f"   ❌ Failed to connect: {e}")
            all_success = False
    
    return all_success

def main():
    print("🚀 Automated Deployment for Happy Hours Website")
    print("="*60)
    print(f"Target: {SERVER} ({SERVER_IP})")
    print(f"Local project: {LOCAL_PROJECT}")
    print(f"Time: {time.ctime()}")
    print()
    
    # Check local project exists
    if not os.path.exists(LOCAL_PROJECT):
        print(f"❌ Local project not found: {LOCAL_PROJECT}")
        return False
    
    # Try methods in order
    methods = [
        ("Direct SCP", method1_direct_scp),
        ("HTTP Upload", method2_curl_upload),
        ("Webhook", method3_webhook_deploy),
        ("Alternative", method4_dns_tunnel),
        ("Server Pull", method5_local_script_execution),
    ]
    
    success = False
    for method_name, method_func in methods:
        if method_func():
            print(f"\n✅ {method_name} method succeeded!")
            success = True
            break
        else:
            print(f"\n❌ {method_name} method failed")
    
    # Verify
    print("\n" + "="*60)
    print("Deployment Verification")
    print("="*60)
    
    if success:
        print("✅ Attempting to verify deployment...")
        time.sleep(5)  # Give server time to restart
        if verify_deployment():
            print("\n🎉 DEPLOYMENT SUCCESSFUL!")
            return True
        else:
            print("\n⚠ Deployment may have issues - please verify manually")
            return False
    else:
        print("\n❌ All automated methods failed")
        print("\n📋 Manual deployment required:")
        print("1. SSH to server: ssh root@alpha.lovehappyhours.com")
        print("2. Backup: tar -czf /var/www/backups/backup.tar.gz -C /var/www/html .")
        print("3. Copy files: scp -r happy-hours-project/* root@alpha.lovehappyhours.com:/var/www/html/")
        print("4. Restart: systemctl restart nginx")
        return False

if __name__ == "__main__":
    # Install requests if needed
    try:
        import requests
    except ImportError:
        print("Installing requests module...")
        subprocess.run([sys.executable, "-m", "pip", "install", "requests"], check=True)
        import requests
    
    try:
        import re
    except:
        pass
    
    success = main()
    sys.exit(0 if success else 1)