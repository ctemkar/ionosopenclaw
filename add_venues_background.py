#!/usr/bin/env python3
"""
Background script to continuously add venues to Bangkok and Mumbai.
Run this in the background to keep adding venues.
"""

import requests
import time
import random
import json
from datetime import datetime

# API endpoint
API_URL = "https://alpha.lovehappyhours.com/api/add_venue"

# Sample data for venues
BANGKOK_VENUES = [
    {"name": "Sky Bar", "address": "63rd Floor, State Tower", "happy_hours": "5:00 PM - 7:00 PM", "description": "Rooftop bar with amazing views"},
    {"name": "Octave Rooftop", "address": "45 Sukhumvit Soi 57", "happy_hours": "4:00 PM - 6:00 PM", "description": "Three-level rooftop bar"},
    {"name": "Vertigo", "address": "61st Floor, Banyan Tree Hotel", "happy_hours": "5:30 PM - 7:30 PM", "description": "Breathtaking city views"},
    {"name": "Red Square", "address": "Sukhumvit Soi 11", "happy_hours": "4:00 PM - 8:00 PM", "description": "Russian-themed bar"},
    {"name": "Iron Fairies", "address": "Thonglor Soi 10", "happy_hours": "5:00 PM - 7:00 PM", "description": "Magical industrial-themed bar"},
    {"name": "TEP Bar", "address": "46/12 Sukhumvit Soi 38", "happy_hours": "4:00 PM - 6:00 PM", "description": "Traditional Thai cultural bar"},
    {"name": "Smalls", "address": "186/3 Sukhumvit Soi 31", "happy_hours": "6:00 PM - 8:00 PM", "description": "Intimate jazz bar"},
    {"name": "Havana Social", "address": "Sukhumvit Soi 11", "happy_hours": "5:00 PM - 7:00 PM", "description": "Cuban-themed speakeasy"},
    {"name": "Sugar Ray", "address": "Sukhumvit Soi 11", "happy_hours": "4:00 PM - 6:00 PM", "description": "You've Just Been Poisoned"},
    {"name": "The Commons", "address": "335 Thonglor 17", "happy_hours": "5:00 PM - 7:00 PM", "description": "Community mall with bars"}
]

MUMBAI_VENUES = [
    {"name": "Aer", "address": "34th Floor, Four Seasons Hotel", "happy_hours": "5:00 PM - 7:00 PM", "description": "Highest rooftop bar in Mumbai"},
    {"name": "Dome", "address": "InterContinental Marine Drive", "happy_hours": "5:30 PM - 7:30 PM", "description": "Rooftop with sea view"},
    {"name": "Asilo", "address": "Palladium Hotel, Lower Parel", "happy_hours": "4:00 PM - 6:00 PM", "description": "Rooftop bar with pool"},
    {"name": "Hype", "address": "Bandra Kurla Complex", "happy_hours": "6:00 PM - 8:00 PM", "description": "Luxury lounge bar"},
    {"name": "Toto's Garage", "address": "30th Road, Bandra West", "happy_hours": "5:00 PM - 7:00 PM", "description": "Rock-themed pub"},
    {"name": "Ghetto", "address": "30th Road, Bandra West", "happy_hours": "4:00 PM - 6:00 PM", "description": "Hip hop and graffiti bar"},
    {"name": "The Little Door", "address": "Andheri West", "happy_hours": "5:00 PM - 7:00 PM", "description": "Speakeasy-style bar"},
    {"name": "Bombay Cocktail Bar", "address": "Fort", "happy_hours": "5:30 PM - 7:30 PM", "description": "Classic cocktails"},
    {"name": "Slink & Bardot", "address": "Worli", "happy_hours": "6:00 PM - 8:00 PM", "description": "French-inspired bar"},
    {"name": "The Daily", "address": "Bandra West", "happy_hours": "4:00 PM - 6:00 PM", "description": "All-day bar and bistro"}
]

def add_venue(city, venue_data):
    """Add a venue to the database"""
    data = {
        "name": venue_data["name"],
        "city": city,
        "address": venue_data["address"],
        "happy_hours": venue_data["happy_hours"],
        "description": venue_data["description"]
    }
    
    try:
        response = requests.post(API_URL, json=data, timeout=10)
        if response.status_code == 200:
            print(f"[{datetime.now().strftime('%H:%M:%S')}] Added {venue_data['name']} to {city}")
            return True
        else:
            print(f"[{datetime.now().strftime('%H:%M:%S')}] Failed to add {venue_data['name']}: {response.status_code}")
            return False
    except Exception as e:
        print(f"[{datetime.now().strftime('%H:%M:%S')}] Error adding {venue_data['name']}: {e}")
        return False

def main():
    print(f"[{datetime.now().strftime('%H:%M:%S')}] Starting background venue addition...")
    print(f"[{datetime.now().strftime('%H:%M:%S')}] Will add venues to Bangkok and Mumbai every 5-10 minutes")
    
    bangkok_index = 0
    mumbai_index = 0
    
    while True:
        # Add a venue to Bangkok
        if bangkok_index < len(BANGKOK_VENUES):
            add_venue("Bangkok", BANGKOK_VENUES[bangkok_index])
            bangkok_index += 1
        
        # Add a venue to Mumbai
        if mumbai_index < len(MUMBAI_VENUES):
            add_venue("Mumbai", MUMBAI_VENUES[mumbai_index])
            mumbai_index += 1
        
        # If we've added all venues, start over
        if bangkok_index >= len(BANGKOK_VENUES) and mumbai_index >= len(MUMBAI_VENUES):
            print(f"[{datetime.now().strftime('%H:%M:%S')}] All venues added. Restarting from beginning...")
            bangkok_index = 0
            mumbai_index = 0
        
        # Wait for 5-10 minutes before adding more
        wait_time = random.randint(300, 600)  # 5-10 minutes in seconds
        print(f"[{datetime.now().strftime('%H:%M:%S')}] Waiting {wait_time//60} minutes before next addition...")
        time.sleep(wait_time)

if __name__ == "__main__":
    main()