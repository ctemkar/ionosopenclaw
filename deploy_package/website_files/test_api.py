#!/usr/bin/env python3
"""
Test script for the Happy Hours Flask API
"""

import requests
import json

BASE_URL = "http://localhost:5000/api"

def test_endpoint(endpoint, params=None):
    """Test an API endpoint"""
    try:
        url = f"{BASE_URL}/{endpoint}"
        response = requests.get(url, params=params)
        
        print(f"\n{'='*60}")
        print(f"Testing: {url}")
        if params:
            print(f"Params: {params}")
        print(f"Status Code: {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print(f"Success: {data.get('success', False)}")
            
            if data.get('success'):
                # Print summary information
                if 'count' in data:
                    print(f"Count: {data['count']}")
                if 'total' in data:
                    print(f"Total: {data['total']}")
                if 'stats' in data:
                    print(f"Stats: {json.dumps(data['stats'], indent=2)}")
                
                # Show first few items if available
                for key in ['businesses', 'cities', 'results']:
                    if key in data and data[key]:
                        print(f"\nFirst {min(3, len(data[key]))} {key}:")
                        for i, item in enumerate(data[key][:3]):
                            print(f"  {i+1}. {item.get('name', item.get('id', 'Unknown'))}")
                        break
            else:
                print(f"Error: {data.get('error', 'Unknown error')}")
        else:
            print(f"Error: {response.text}")
            
    except requests.exceptions.ConnectionError:
        print(f"\n{'='*60}")
        print(f"ERROR: Could not connect to {BASE_URL}")
        print("Make sure the Flask app is running (python app.py)")
    except Exception as e:
        print(f"\n{'='*60}")
        print(f"ERROR: {type(e).__name__}: {e}")

def main():
    print("Happy Hours Flask API Test")
    print("="*60)
    
    # Test health check
    test_endpoint("health")
    
    # Test getting all businesses
    test_endpoint("businesses")
    
    # Test getting businesses with filters
    test_endpoint("businesses", {"city": "Bangkok"})
    test_endpoint("businesses", {"has_happy_hours": "true"})
    test_endpoint("businesses", {"limit": 5})
    
    # Test getting cities
    test_endpoint("cities")
    
    # Test getting stats
    test_endpoint("stats")
    
    # Test search
    test_endpoint("search", {"q": "rooftop"})
    
    print(f"\n{'='*60}")
    print("API Test Complete")
    print("="*60)

if __name__ == "__main__":
    main()