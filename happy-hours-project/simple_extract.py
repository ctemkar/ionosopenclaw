#!/usr/bin/env python3
import re
import json

def extract_businesses():
    """Extract business data from SQL file."""
    
    with open('/root/openclaw/custcalls_exp.sql', 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()
    
    # Find all business records (they start with UUID-like patterns)
    # Pattern: ('uuid', number, 'name', ...)
    pattern = r"\('([0-9a-f-]+)',\s*(\d+),\s*'([^']+)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*'([^']*)',\s*([\d\.]+),\s*([\d\.]+)\)"
    
    businesses = []
    
    for match in re.finditer(pattern, content, re.IGNORECASE):
        try:
            business = {
                'id': match.group(1),
                'row_id': int(match.group(2)),
                'name': match.group(3),
                'description': match.group(4),
                'address': match.group(5),
                'category': match.group(6),
                'city': match.group(7),
                'country': match.group(8),
                'website': match.group(9),
                'image_link': match.group(10),
                'logo_link': match.group(11) if match.group(11) != 'NULL' else None,
                'open_hours': match.group(12),
                'happy_hour_start': match.group(13) if match.group(13) != 'NULL' else None,
                'happy_hour_end': match.group(14) if match.group(14) != 'NULL' else None,
                'has_happy_hours': bool(int(match.group(15))) if match.group(15) and match.group(15).isdigit() else False,
                'telephone': match.group(16),
                'remark': match.group(17) if match.group(17) != 'NULL' else None,
                'update_date': match.group(18) if match.group(18) != 'NULL' else None,
                'image': match.group(19) if match.group(19) != 'NULL' else None,
                'logo': match.group(20) if match.group(20) != 'NULL' else None,
                'latitude': float(match.group(21)),
                'longitude': float(match.group(22))
            }
            
            # Determine actual city from address
            address_lower = business['address'].lower()
            if 'mumbai' in address_lower or 'bandra' in address_lower or 'andheri' in address_lower:
                business['actual_city'] = 'Mumbai'
            else:
                business['actual_city'] = business['city']
            
            businesses.append(business)
        except Exception as e:
            print(f"Error parsing record: {e}")
            continue
    
    return businesses

def main():
    print("Extracting business data...")
    businesses = extract_businesses()
    
    print(f"Found {len(businesses)} businesses")
    
    # Group by city
    cities = {}
    for business in businesses:
        city = business['actual_city']
        if city not in cities:
            cities[city] = []
        cities[city].append(business)
    
    print(f"\nBusinesses by city:")
    for city, city_businesses in cities.items():
        print(f"  {city}: {len(city_businesses)} businesses")
    
    # Save to JSON
    with open('businesses.json', 'w', encoding='utf-8') as f:
        json.dump(businesses, f, indent=2, ensure_ascii=False)
    
    # Save cities summary
    cities_summary = {}
    for city, city_businesses in cities.items():
        cities_summary[city] = {
            'count': len(city_businesses),
            'business_names': [b['name'] for b in city_businesses[:10]]
        }
    
    with open('cities_summary.json', 'w', encoding='utf-8') as f:
        json.dump(cities_summary, f, indent=2, ensure_ascii=False)
    
    # Show sample businesses
    print(f"\nSample businesses:")
    for i, business in enumerate(businesses[:3]):
        print(f"\nBusiness {i+1}:")
        print(f"  Name: {business['name']}")
        print(f"  City: {business['city']} (actual: {business['actual_city']})")
        print(f"  Address: {business['address'][:50]}...")
        print(f"  Open Hours: {business['open_hours']}")
        print(f"  Happy Hours: {business['happy_hour_start']} - {business['happy_hour_end']}")
        print(f"  Location: {business['latitude']}, {business['longitude']}")

if __name__ == "__main__":
    main()