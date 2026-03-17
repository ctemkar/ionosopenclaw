#!/usr/bin/env python3
"""
Business Hours Scraper
Scrapes business hours from venue websites and updates data.js
Runs as a background job via cron
"""

import json
import re
import time
import random
import logging
from datetime import datetime
from urllib.parse import urlparse
import requests
from bs4 import BeautifulSoup

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('/root/.openclaw/workspace-bot1/scrape_hours.log'),
        logging.StreamHandler()
    ]
)
logger = logging.getLogger(__name__)

# Common patterns for business hours
HOURS_PATTERNS = [
    r'(?:mon|tue|wed|thu|fri|sat|sun|monday|tuesday|wednesday|thursday|friday|saturday|sunday)[\s:]*(\d{1,2}[:.]?\d{2}\s*[apAP][mM]?\s*[-–—to]+\s*\d{1,2}[:.]?\d{2}\s*[apAP][mM]?)',
    r'(?:open|hours?)[\s:]*(\d{1,2}[:.]?\d{2}\s*[apAP][mM]?\s*[-–—to]+\s*\d{1,2}[:.]?\d{2}\s*[apAP][mM]?)',
    r'(\d{1,2}[:.]?\d{2}\s*[apAP][mM]?\s*[-–—]+\s*\d{1,2}[:.]?\d{2}\s*[apAP][mM]?)',
    r'(?:mon|tue|wed|thu|fri|sat|sun)[\s:]*(\d{1,2}[:.]?\d{2}\s*-\s*\d{1,2}[:.]?\d{2})',
]

def extract_hours_from_text(text):
    """Extract business hours from text using regex patterns."""
    text_lower = text.lower()
    hours_found = []
    
    for pattern in HOURS_PATTERNS:
        matches = re.finditer(pattern, text_lower, re.IGNORECASE)
        for match in matches:
            hour_text = match.group(1).strip()
            # Clean up the hours text
            hour_text = re.sub(r'\s+', ' ', hour_text)  # Normalize spaces
            hour_text = hour_text.replace('.', ':')     # Convert 12.00 to 12:00
            hours_found.append(hour_text)
    
    return list(set(hours_found))  # Remove duplicates

def scrape_website(url):
    """Scrape a website for business hours."""
    try:
        headers = {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
        }
        
        logger.info(f"Scraping {url}")
        response = requests.get(url, headers=headers, timeout=10)
        response.raise_for_status()
        
        soup = BeautifulSoup(response.content, 'html.parser')
        
        # Remove scripts and styles
        for script in soup(["script", "style"]):
            script.decompose()
        
        # Get all text
        text = soup.get_text()
        lines = [line.strip() for line in text.split('\n') if line.strip()]
        clean_text = ' '.join(lines)
        
        # Look for hours in the text
        hours = extract_hours_from_text(clean_text)
        
        # Also look for specific HTML elements that might contain hours
        hours_elements = soup.find_all(['div', 'span', 'p', 'td'], 
                                      string=re.compile(r'hour|open|close|mon|tue|wed|thu|fri|sat|sun', re.I))
        
        for elem in hours_elements:
            elem_hours = extract_hours_from_text(elem.get_text())
            hours.extend(elem_hours)
        
        # Also check meta tags
        for meta in soup.find_all('meta'):
            content = meta.get('content', '')
            if content:
                meta_hours = extract_hours_from_text(content)
                hours.extend(meta_hours)
        
        # Remove duplicates and empty strings
        hours = list(set([h for h in hours if h]))
        
        if hours:
            logger.info(f"Found hours for {url}: {hours[:3]}")  # Log first 3 hours
            return '; '.join(hours[:5])  # Return up to 5 hours entries
        
        return None
        
    except Exception as e:
        logger.error(f"Error scraping {url}: {str(e)}")
        return None

def update_business_data():
    """Update data.js with scraped business hours."""
    try:
        # Read the current data.js file
        with open('/root/.openclaw/workspace-bot1/deploy_package/website_files/data.js', 'r') as f:
            content = f.read()
        
        # Extract the JavaScript object (window.businessData = { businesses: [...] })
        # Use a more robust regex to capture the entire object
        match = re.search(r'window\.businessData\s*=\s*({[\s\S]*?});\s*$', content)
        if not match:
            logger.error("Could not find businessData in data.js")
            return
        
        # Convert JavaScript object to valid JSON
        js_obj_str = match.group(1)
        # Fix unquoted property names
        json_str = re.sub(r'(\s*)(\w+)(\s*):', r'\1"\2"\3:', js_obj_str)
        
        # Parse the JSON and extract businesses array
        data_obj = json.loads(json_str)
        json_str = json.dumps(data_obj.get('businesses', []))
        businesses = json.loads(json_str)
        
        updated_count = 0
        total_with_websites = 0
        
        for business in businesses:
            # Only scrape if we have a website and no hours or empty hours
            if (business.get('website') and 
                business.get('website').startswith('http') and
                (not business.get('open_hours') or 
                 business.get('open_hours') in ['', '--:-- - --:--'])):
                
                total_with_websites += 1
                
                # Don't scrape too fast to be polite
                time.sleep(random.uniform(1, 3))
                
                hours = scrape_website(business['website'])
                if hours:
                    business['open_hours'] = hours
                    updated_count += 1
                    logger.info(f"Updated {business['name']}: {hours}")
                
                # Save progress every 5 updates
                if updated_count % 5 == 0:
                    save_progress(content, businesses, match)
        
        # Save final updates
        if updated_count > 0:
            save_progress(content, businesses, match)
            logger.info(f"Updated {updated_count}/{total_with_websites} businesses with hours")
        else:
            logger.info("No updates needed")
            
    except Exception as e:
        logger.error(f"Error updating business data: {str(e)}")

def save_progress(original_content, businesses, match):
    """Save updated data back to data.js."""
    try:
        # Replace the businesses array in the original content
        updated_json = json.dumps(businesses, indent=2)
        updated_content = original_content.replace(match.group(1), updated_json)
        
        # Write back to file
        with open('/root/.openclaw/workspace-bot1/deploy_package/website_files/data.js', 'w') as f:
            f.write(updated_content)
        
        # Also update the happy-hours-project version
        with open('/root/.openclaw/workspace-bot1/happy-hours-project/data.js', 'w') as f:
            f.write(updated_content)
        
        logger.info("Data files updated successfully")
        
    except Exception as e:
        logger.error(f"Error saving data: {str(e)}")

def main():
    """Main function to run the scraper."""
    logger.info("=" * 60)
    logger.info("Starting business hours scraper")
    logger.info(f"Time: {datetime.now().isoformat()}")
    logger.info("=" * 60)
    
    try:
        update_business_data()
        logger.info("Scraping completed successfully")
    except Exception as e:
        logger.error(f"Scraping failed: {str(e)}")
    
    logger.info("=" * 60)
    logger.info("Scraping job finished")
    logger.info("=" * 60)

if __name__ == "__main__":
    main()